-- =====================================================
-- MASS Migration 005
-- Business Logic Functions
-- =====================================================


-- =====================================================
-- 0. VERIFY REQUIRED CRYPTO FUNCTIONS
-- =====================================================

CREATE SCHEMA IF NOT EXISTS extensions;

CREATE EXTENSION IF NOT EXISTS pgcrypto
WITH SCHEMA extensions;


DO $$
BEGIN
    IF to_regprocedure(
        'extensions.gen_random_bytes(integer)'
    ) IS NULL THEN
        RAISE EXCEPTION
            'Required function extensions.gen_random_bytes(integer) is missing';
    END IF;

    IF to_regprocedure(
        'extensions.crypt(text,text)'
    ) IS NULL THEN
        RAISE EXCEPTION
            'Required function extensions.crypt(text,text) is missing';
    END IF;

    IF to_regprocedure(
        'extensions.gen_salt(text)'
    ) IS NULL THEN
        RAISE EXCEPTION
            'Required function extensions.gen_salt(text) is missing';
    END IF;
END;
$$;


-- =====================================================
-- 1. ADD OTP FAILED ATTEMPTS
-- =====================================================

ALTER TABLE public.student_auth_otps
ADD COLUMN IF NOT EXISTS failed_attempts SMALLINT
NOT NULL DEFAULT 0;


UPDATE public.student_auth_otps
SET failed_attempts = 0
WHERE failed_attempts IS NULL;


ALTER TABLE public.student_auth_otps
ALTER COLUMN failed_attempts SET DEFAULT 0;


ALTER TABLE public.student_auth_otps
ALTER COLUMN failed_attempts SET NOT NULL;


DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_catalog.pg_constraint
        WHERE conname =
            'student_auth_otps_failed_attempts_check'
          AND conrelid =
            'public.student_auth_otps'::REGCLASS
    ) THEN
        ALTER TABLE public.student_auth_otps
        ADD CONSTRAINT
            student_auth_otps_failed_attempts_check
        CHECK (
            failed_attempts BETWEEN 0 AND 5
        );
    END IF;
END;
$$;


-- =====================================================
-- 2. GENERATE PERMANENT STUDENT ID
-- =====================================================

CREATE OR REPLACE FUNCTION public.generate_student_id(
    _admission_class TEXT,
    _enrollment_year INTEGER
)
RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_sequence INTEGER;
    v_student_id TEXT;
BEGIN
    IF NOT public.is_teacher() THEN
        RAISE EXCEPTION
            'Only teachers can generate Student IDs';
    END IF;

    IF _admission_class IS NULL
       OR _admission_class !~ '^[0-9]{2}$'
    THEN
        RAISE EXCEPTION
            'Invalid admission class';
    END IF;

    IF _enrollment_year IS NULL
       OR _enrollment_year < 1900
       OR _enrollment_year > 9999
    THEN
        RAISE EXCEPTION
            'Invalid enrollment year';
    END IF;

    INSERT INTO public.student_id_counters (
        admission_class,
        enrollment_year,
        last_sequence_number
    )
    VALUES (
        _admission_class,
        _enrollment_year,
        1
    )
    ON CONFLICT (
        admission_class,
        enrollment_year
    )
    DO UPDATE
    SET last_sequence_number =
        public.student_id_counters.last_sequence_number + 1
    RETURNING last_sequence_number
    INTO v_sequence;

    v_student_id :=
        'MASS-01-' ||
        _admission_class || '-' ||
        _enrollment_year::TEXT || '-' ||
        pg_catalog.lpad(
            v_sequence::TEXT,
            GREATEST(
                3,
                pg_catalog.length(v_sequence::TEXT)
            ),
            '0'
        );

    RETURN v_student_id;
END;
$$;


REVOKE ALL ON FUNCTION
public.generate_student_id(TEXT, INTEGER)
FROM PUBLIC, anon, authenticated;


-- =====================================================
-- 3. GENERATE CLASS ROLL NUMBER
-- =====================================================

CREATE OR REPLACE FUNCTION public.generate_roll_number(
    _class_id UUID
)
RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_next_number BIGINT;
    v_roll_number TEXT;
    v_search_limit BIGINT;
BEGIN
    IF NOT public.is_teacher() THEN
        RAISE EXCEPTION
            'Only teachers can generate roll numbers';
    END IF;

    PERFORM 1
    FROM public.classes
    WHERE id = _class_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Class not found';
    END IF;

    SELECT COUNT(*) + 1
    INTO v_search_limit
    FROM public.enrollments
    WHERE class_id = _class_id;

    SELECT candidate.number
    INTO v_next_number
    FROM pg_catalog.generate_series(
        1::BIGINT,
        v_search_limit
    ) AS candidate(number)
    WHERE NOT EXISTS (
        SELECT 1
        FROM public.enrollments AS e
        WHERE e.class_id = _class_id
          AND e.roll_number ~ '^[0-9]+$'
          AND COALESCE(
              NULLIF(
                  pg_catalog.ltrim(e.roll_number, '0'),
                  ''
              ),
              '0'
          ) = candidate.number::TEXT
    )
    ORDER BY candidate.number
    LIMIT 1;

    v_roll_number :=
        pg_catalog.lpad(
            v_next_number::TEXT,
            GREATEST(
                2,
                pg_catalog.length(v_next_number::TEXT)
            ),
            '0'
        );

    RETURN v_roll_number;
END;
$$;


REVOKE ALL ON FUNCTION
public.generate_roll_number(UUID)
FROM PUBLIC, anon, authenticated;


-- =====================================================
-- 4. STUDENT ADMISSION FUNCTION
-- Creates primary student record (with user_id = NULL)
-- and initial enrollment without requiring a profile.
-- =====================================================

CREATE OR REPLACE FUNCTION public.admit_student(
    _class_id UUID,
    _full_name TEXT,
    _father_name TEXT,
    _date_of_birth DATE,
    _gender TEXT,
    _parent_contact_number TEXT,
    _home_address TEXT,
    _admission_date DATE,
    _roll_number TEXT DEFAULT NULL
)
RETURNS TABLE (
    out_student_uuid UUID,
    out_permanent_student_id TEXT,
    out_enrollment_uuid UUID,
    out_roll_number TEXT
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_teacher_id UUID;
    v_class_name TEXT;
    v_academic_year TEXT;
    v_enrollment_year INTEGER;
    v_student_id TEXT;
    v_roll_number TEXT;
    v_student_uuid UUID;
    v_enrollment_uuid UUID;
BEGIN
    IF NOT public.is_teacher() THEN
        RAISE EXCEPTION
            'Only teachers can admit students';
    END IF;

    SELECT t.id
    INTO v_teacher_id
    FROM public.teachers AS t
    WHERE t.user_id = auth.uid()
      AND t.is_active = TRUE;

    IF v_teacher_id IS NULL THEN
        RAISE EXCEPTION
            'Active teacher record not found';
    END IF;

    SELECT
        c.class_name,
        c.academic_year
    INTO
        v_class_name,
        v_academic_year
    FROM public.classes AS c
    WHERE c.id = _class_id
      AND c.teacher_id = v_teacher_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Class not found or not assigned to this teacher';
    END IF;

    IF v_class_name !~ '^[0-9]{2}$' THEN
        RAISE EXCEPTION
            'Invalid admission class code';
    END IF;

    IF v_academic_year !~ '^[0-9]{4}-[0-9]{4}$' THEN
        RAISE EXCEPTION
            'Academic year must use YYYY-YYYY format';
    END IF;

    v_enrollment_year := LEFT(v_academic_year, 4)::INTEGER;

    IF NULLIF(pg_catalog.btrim(_full_name), '') IS NULL
       OR NULLIF(pg_catalog.btrim(_father_name), '') IS NULL
       OR NULLIF(
           pg_catalog.btrim(_parent_contact_number), ''
       ) IS NULL
       OR NULLIF(pg_catalog.btrim(_home_address), '') IS NULL
    THEN
        RAISE EXCEPTION
            'Required student information is missing';
    END IF;

    IF _date_of_birth IS NULL
       OR _admission_date IS NULL
    THEN
        RAISE EXCEPTION
            'Date of birth and admission date are required';
    END IF;

    v_student_id :=
        public.generate_student_id(
            v_class_name,
            v_enrollment_year
        );

    IF _roll_number IS NULL THEN

        v_roll_number :=
            public.generate_roll_number(_class_id);

    ELSE

        v_roll_number := pg_catalog.btrim(_roll_number);

        IF v_roll_number = '' THEN
            RAISE EXCEPTION
                'Roll number cannot be empty';
        END IF;

        IF EXISTS (
            SELECT 1
            FROM public.enrollments AS e
            WHERE e.class_id = _class_id
              AND (
                  e.roll_number = v_roll_number
                  OR (
                      e.roll_number ~ '^[0-9]+$'
                      AND v_roll_number ~ '^[0-9]+$'
                      AND COALESCE(
                          NULLIF(
                              pg_catalog.ltrim(
                                  e.roll_number,
                                  '0'
                              ),
                              ''
                          ),
                          '0'
                      ) = COALESCE(
                          NULLIF(
                              pg_catalog.ltrim(
                                  v_roll_number,
                                  '0'
                              ),
                              ''
                          ),
                          '0'
                      )
                  )
              )
        ) THEN
            RAISE EXCEPTION
                'This roll number is already assigned in this class';
        END IF;

    END IF;

    INSERT INTO public.students (
        user_id,
        permanent_student_id,
        initial_admission_class,
        initial_enrollment_year,
        student_sequence_number,
        full_name,
        father_name,
        date_of_birth,
        gender,
        parent_contact_number,
        home_address,
        admission_date
    )
    VALUES (
        NULL,
        v_student_id,
        v_class_name,
        v_enrollment_year,
        pg_catalog.split_part(
            v_student_id,
            '-',
            5
        )::INTEGER,
        pg_catalog.btrim(_full_name),
        pg_catalog.btrim(_father_name),
        _date_of_birth,
        _gender,
        pg_catalog.btrim(_parent_contact_number),
        pg_catalog.btrim(_home_address),
        _admission_date
    )
    RETURNING id
    INTO v_student_uuid;

    INSERT INTO public.enrollments (
        student_id,
        class_id,
        academic_year,
        roll_number
    )
    VALUES (
        v_student_uuid,
        _class_id,
        v_academic_year,
        v_roll_number
    )
    RETURNING id
    INTO v_enrollment_uuid;

    out_student_uuid := v_student_uuid;
    out_permanent_student_id := v_student_id;
    out_enrollment_uuid := v_enrollment_uuid;
    out_roll_number := v_roll_number;

    RETURN NEXT;
END;
$$;


REVOKE ALL ON FUNCTION
public.admit_student(
    UUID,
    TEXT,
    TEXT,
    DATE,
    TEXT,
    TEXT,
    TEXT,
    DATE,
    TEXT
)
FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION
public.admit_student(
    UUID,
    TEXT,
    TEXT,
    DATE,
    TEXT,
    TEXT,
    TEXT,
    DATE,
    TEXT
)
TO authenticated;


-- =====================================================
-- 5. GENERATE STUDENT ACTIVATION OTP
-- =====================================================

CREATE OR REPLACE FUNCTION public.generate_student_activation_otp(
    _student_id UUID
)
RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_otp TEXT;
    v_bytes BYTEA;
    v_number BIGINT;
    v_teacher_id UUID;
    v_student_exists BOOLEAN;
BEGIN
    IF NOT public.is_teacher() THEN
        RAISE EXCEPTION
            'Only teachers can generate activation OTP';
    END IF;

    SELECT t.id
    INTO v_teacher_id
    FROM public.teachers AS t
    WHERE t.user_id = auth.uid()
      AND t.is_active = TRUE;

    IF v_teacher_id IS NULL THEN
        RAISE EXCEPTION
            'Active teacher record not found';
    END IF;

    SELECT EXISTS (
        SELECT 1
        FROM public.students AS s
        JOIN public.enrollments AS e
            ON e.student_id = s.id
        JOIN public.classes AS c
            ON c.id = e.class_id
        WHERE s.id = _student_id
          AND s.is_active = TRUE
          AND e.is_current = TRUE
          AND c.teacher_id = v_teacher_id
    )
    INTO v_student_exists;

    IF NOT v_student_exists THEN
        RAISE EXCEPTION
            'Student not found or not assigned to this teacher';
    END IF;

    v_bytes := extensions.gen_random_bytes(4);

    v_number :=
        (
            pg_catalog.get_byte(v_bytes, 0)::BIGINT
            * 16777216
        )
        +
        (
            pg_catalog.get_byte(v_bytes, 1)::BIGINT
            * 65536
        )
        +
        (
            pg_catalog.get_byte(v_bytes, 2)::BIGINT
            * 256
        )
        +
        pg_catalog.get_byte(v_bytes, 3)::BIGINT;

    v_otp := pg_catalog.lpad(
        (v_number % 10000)::TEXT,
        4,
        '0'
    );

    UPDATE public.student_auth_otps
    SET used_at = pg_catalog.now()
    WHERE student_id = _student_id
      AND otp_type = 'activation'
      AND used_at IS NULL;

    INSERT INTO public.student_auth_otps (
        student_id,
        otp_type,
        otp_hash,
        expires_at,
        created_by
    )
    VALUES (
        _student_id,
        'activation',
        extensions.crypt(
            v_otp,
            extensions.gen_salt('bf')
        ),
        pg_catalog.now() + INTERVAL '10 minutes',
        auth.uid()
    );

    RETURN v_otp;
END;
$$;


REVOKE ALL ON FUNCTION
public.generate_student_activation_otp(UUID)
FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION
public.generate_student_activation_otp(UUID)
TO authenticated;


-- =====================================================
-- 6. VERIFY STUDENT ACTIVATION OTP
-- =====================================================

CREATE OR REPLACE FUNCTION public.verify_student_activation_otp(
    _permanent_student_id TEXT,
    _otp TEXT
)
RETURNS UUID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_otp_id UUID;
    v_otp_hash TEXT;
    v_user_id UUID;
    v_failed_attempts SMALLINT;
BEGIN
    IF _permanent_student_id IS NULL
       OR pg_catalog.btrim(_permanent_student_id) = ''
       OR _otp IS NULL
       OR _otp !~ '^[0-9]{4}$'
    THEN
        RAISE EXCEPTION
            'Invalid activation details';
    END IF;

    SELECT
        o.id,
        o.otp_hash,
        o.failed_attempts,
        s.user_id
    INTO
        v_otp_id,
        v_otp_hash,
        v_failed_attempts,
        v_user_id
    FROM public.student_auth_otps AS o
    JOIN public.students AS s
        ON s.id = o.student_id
    WHERE s.permanent_student_id = _permanent_student_id
      AND s.is_active = TRUE
      AND o.otp_type = 'activation'
      AND o.used_at IS NULL
      AND o.expires_at > pg_catalog.now()
      AND o.failed_attempts < 5
    ORDER BY o.created_at DESC
    LIMIT 1
    FOR UPDATE OF o;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Invalid or expired activation OTP';
    END IF;

    IF extensions.crypt(_otp, v_otp_hash)
       IS DISTINCT FROM v_otp_hash
    THEN
        UPDATE public.student_auth_otps
        SET
            failed_attempts = failed_attempts + 1,
            used_at = CASE
                WHEN failed_attempts + 1 >= 5
                THEN pg_catalog.now()
                ELSE NULL
            END
        WHERE id = v_otp_id;

        RETURN NULL;
    END IF;

    UPDATE public.student_auth_otps
    SET used_at = pg_catalog.now()
    WHERE id = v_otp_id;

    RETURN v_user_id;
END;
$$;


REVOKE ALL ON FUNCTION
public.verify_student_activation_otp(TEXT, TEXT)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION
public.verify_student_activation_otp(TEXT, TEXT)
TO service_role;


-- =====================================================
-- END OF MASS MIGRATION 005
-- =====================================================