-- =====================================================
-- MASS MIGRATION 006  (CORRECTED FINAL VERSION)
-- Subjects, Class Subjects, Weekly Timetable,
-- Class Teacher Synchronization, Subject Teacher Access
-- and Security Hardening
--
-- File:
-- supabase/migrations/202612030006_create_subjects_and_timetable.sql
--
-- IMPORTANT DESIGN NOTES
-- 1. This migration creates STRUCTURE, RULES and SECURITY only.
--    It does NOT seed teacher assignments, class subjects or
--    timetable rows, because those need real teacher/class IDs.
--    After this migration, run the admin setup function:
--    public.mass_setup_school_timetable('<academic_year>')
-- 2. The teacher of a timetable row is DERIVED from
--    subjects.teacher_id (one subject = one teacher).
--    timetable has no separate teacher_id column, so a
--    subject/teacher mismatch is impossible.
-- 3. Timetable completeness and P1 consistency are checked by
--    DEFERRED constraint triggers at COMMIT time, under a
--    per-class advisory lock.
-- =====================================================


-- =====================================================
-- 0. SAFETY PRE-CHECKS
-- =====================================================

DO $$
BEGIN
    IF to_regclass('public.profiles') IS NULL
       OR to_regclass('public.classes') IS NULL
       OR to_regclass('public.students') IS NULL
       OR to_regclass('public.enrollments') IS NULL
    THEN
        RAISE EXCEPTION
            'Migrations 001-005 must be applied before Migration 006';
    END IF;

    IF to_regclass('public.subjects') IS NOT NULL
       OR to_regclass('public.class_subjects') IS NOT NULL
       OR to_regclass('public.timetable') IS NOT NULL
    THEN
        RAISE EXCEPTION
            'subjects, class_subjects or timetable already exists. Manual review required.';
    END IF;

    IF to_regprocedure('public.is_teacher()') IS NULL
       OR to_regprocedure('public.is_teacher_of_class(uuid)') IS NULL
       OR to_regprocedure('public.is_student_in_class(uuid)') IS NULL
    THEN
        RAISE EXCEPTION
            'Migration 004 helper functions are missing';
    END IF;
END;
$$;


-- =====================================================
-- 1. SUBJECTS
-- Each subject has exactly one subject teacher.
-- One teacher can be assigned to only one subject.
-- teacher_id stays NULL until the setup function runs.
-- =====================================================

CREATE TABLE public.subjects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    subject_name TEXT NOT NULL,

    -- Subject teacher (profile with role = 'teacher')
    teacher_id UUID,

    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT subjects_subject_name_unique
        UNIQUE (subject_name),

    CONSTRAINT subjects_teacher_id_fkey
        FOREIGN KEY (teacher_id)
        REFERENCES public.profiles (id)
        ON DELETE RESTRICT,

    -- One teacher cannot be assigned to multiple subjects.
    -- Deferrable so teachers can be swapped in one statement.
    CONSTRAINT subjects_teacher_id_unique
        UNIQUE (teacher_id)
        DEFERRABLE INITIALLY IMMEDIATE,

    CONSTRAINT subjects_name_check
        CHECK (
            BTRIM(subject_name) <> ''
            AND subject_name = BTRIM(subject_name)
        )
);

-- Static reference data (no UUIDs invented).
INSERT INTO public.subjects (subject_name)
VALUES
    ('English'),
    ('Urdu'),
    ('Mathematics'),
    ('Science'),
    ('Islamiat'),
    ('Social Studies');


-- =====================================================
-- 2. CLASS SUBJECTS
-- Every class can have all six subjects.
-- NOTE: UNIQUE (class_id, subject_id) must stay
-- NON-deferrable because timetable references it.
-- =====================================================

CREATE TABLE public.class_subjects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    class_id UUID NOT NULL,
    subject_id UUID NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    CONSTRAINT class_subjects_class_id_fkey
        FOREIGN KEY (class_id)
        REFERENCES public.classes (id)
        ON DELETE RESTRICT,

    CONSTRAINT class_subjects_subject_id_fkey
        FOREIGN KEY (subject_id)
        REFERENCES public.subjects (id)
        ON DELETE RESTRICT,

    -- No duplicate class-subject assignment.
    CONSTRAINT class_subjects_class_subject_unique
        UNIQUE (class_id, subject_id)
);


-- =====================================================
-- 3. TIMETABLE
-- Day:    1 Monday ... 6 Saturday (Sunday = holiday)
-- Period: 1 ... 6
-- =====================================================

CREATE TABLE public.timetable (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    class_id UUID NOT NULL,
    subject_id UUID NOT NULL,

    day_of_week SMALLINT NOT NULL,
    period_number SMALLINT NOT NULL,

    start_time TIME NOT NULL,
    end_time TIME NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    -- Direct foreign keys (also allow API embedding).
    CONSTRAINT timetable_class_id_fkey
        FOREIGN KEY (class_id)
        REFERENCES public.classes (id)
        ON DELETE RESTRICT,

    CONSTRAINT timetable_subject_id_fkey
        FOREIGN KEY (subject_id)
        REFERENCES public.subjects (id)
        ON DELETE RESTRICT,

    -- Subject must be assigned to that class.
    CONSTRAINT timetable_class_subject_fkey
        FOREIGN KEY (class_id, subject_id)
        REFERENCES public.class_subjects (class_id, subject_id)
        ON DELETE RESTRICT,

    -- A class has only one subject in a given period.
    CONSTRAINT timetable_class_day_period_unique
        UNIQUE (class_id, day_of_week, period_number)
        DEFERRABLE INITIALLY IMMEDIATE,

    -- A teacher cannot teach two classes at the same time.
    -- (subjects.teacher_id is unique, so one subject = one
    -- teacher; one subject cannot be in two classes at once.)
    CONSTRAINT timetable_subject_day_period_unique
        UNIQUE (subject_id, day_of_week, period_number)
        DEFERRABLE INITIALLY IMMEDIATE,

    CONSTRAINT timetable_day_check
        CHECK (day_of_week BETWEEN 1 AND 6),

    CONSTRAINT timetable_period_check
        CHECK (period_number BETWEEN 1 AND 6),

    -- Approved school timings.
    CONSTRAINT timetable_period_time_check
        CHECK (
            CASE period_number
                WHEN 1 THEN start_time = TIME '08:00'
                        AND end_time   = TIME '09:00'
                WHEN 2 THEN start_time = TIME '09:00'
                        AND end_time   = TIME '10:00'
                WHEN 3 THEN start_time = TIME '10:00'
                        AND end_time   = TIME '11:00'
                WHEN 4 THEN start_time = TIME '11:00'
                        AND end_time   = TIME '12:00'
                WHEN 5 THEN start_time = TIME '12:00'
                        AND end_time   = TIME '13:00'
                WHEN 6 THEN start_time = TIME '13:00'
                        AND end_time   = TIME '14:00'
                ELSE FALSE
            END
        )
);


-- =====================================================
-- 4. INDEXES
-- (UNIQUE constraints already create indexes for
--  subjects.teacher_id, timetable class/day/period and
--  timetable subject/day/period.)
-- =====================================================

CREATE INDEX idx_class_subjects_subject
ON public.class_subjects (subject_id);

CREATE INDEX idx_timetable_class_subject
ON public.timetable (class_id, subject_id);

CREATE INDEX idx_timetable_class_period
ON public.timetable (class_id, period_number);


-- =====================================================
-- 5. SUBJECT TEACHER ROLE VALIDATION
-- Assigned subject teacher must have role = 'teacher'.
-- =====================================================

CREATE OR REPLACE FUNCTION public.validate_mass_subject_teacher()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_role TEXT;
BEGIN
    IF NEW.teacher_id IS NULL THEN
        RETURN NEW;
    END IF;

    -- Share-lock the profile so its role cannot change
    -- while this assignment is being saved.
    SELECT p.role
    INTO v_role
    FROM public.profiles AS p
    WHERE p.id = NEW.teacher_id
    FOR SHARE;

    IF v_role IS DISTINCT FROM 'teacher' THEN
        RAISE EXCEPTION
            'Subject teacher must be a profile with teacher role';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_validate_mass_subject_teacher
BEFORE INSERT OR UPDATE OF teacher_id
ON public.subjects
FOR EACH ROW
EXECUTE FUNCTION public.validate_mass_subject_teacher();


-- A profile that is a subject teacher or Class Teacher
-- cannot be changed away from the teacher role.

CREATE OR REPLACE FUNCTION public.protect_mass_teacher_role()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    IF OLD.role = 'teacher'
       AND NEW.role IS DISTINCT FROM 'teacher'
       AND (
           EXISTS (
               SELECT 1 FROM public.subjects AS s
               WHERE s.teacher_id = OLD.id
           )
           OR EXISTS (
               SELECT 1 FROM public.classes AS c
               WHERE c.teacher_id = OLD.id
           )
       )
    THEN
        RAISE EXCEPTION
            'Cannot change role: profile is assigned as subject teacher or Class Teacher';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_protect_mass_teacher_role
BEFORE UPDATE OF role
ON public.profiles
FOR EACH ROW
EXECUTE FUNCTION public.protect_mass_teacher_role();


-- =====================================================
-- 6. CLASS TEACHER PROTECTION
-- Once a class has timetable rows, classes.teacher_id
-- may be changed ONLY by the P1 synchronization function.
-- =====================================================

CREATE OR REPLACE FUNCTION public.protect_mass_class_teacher()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    IF NEW.teacher_id IS DISTINCT FROM OLD.teacher_id
       AND COALESCE(
               pg_catalog.current_setting(
                   'mass.class_teacher_sync', true
               ),
               'off'
           ) <> 'on'
       AND EXISTS (
           SELECT 1
           FROM public.timetable AS t
           WHERE t.class_id = OLD.id
       )
    THEN
        RAISE EXCEPTION
            'Class Teacher is controlled by the P1 timetable teacher. Change the P1 subject teacher instead.';
    END IF;

    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_protect_mass_class_teacher
BEFORE UPDATE OF teacher_id
ON public.classes
FOR EACH ROW
EXECUTE FUNCTION public.protect_mass_class_teacher();


-- =====================================================
-- 7. TIMETABLE VALIDATION AND CLASS TEACHER SYNC
-- All functions below are internal (no API access).
-- =====================================================

-- 7.1 Completeness validation
-- A class either has NO timetable rows, or a COMPLETE
-- Monday-Saturday x 6-period timetable (36 rows).

CREATE OR REPLACE FUNCTION public.mass_validate_timetable_completeness(
    _class_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_count INTEGER;
    v_slots INTEGER;
    v_name TEXT;
    v_subject_total INTEGER;
    v_class_subject_total INTEGER;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM public.timetable AS t
    WHERE t.class_id = _class_id;

    -- No timetable at all: nothing to validate.
    IF v_count = 0 THEN
        RETURN;
    END IF;

    IF v_count <> 36 THEN
        RAISE EXCEPTION
            'Incomplete timetable: class % has % entries, exactly 36 are required',
            _class_id, v_count;
    END IF;

    -- All 6 days x 6 periods must be present.
    SELECT COUNT(DISTINCT (t.day_of_week * 10 + t.period_number))
    INTO v_slots
    FROM public.timetable AS t
    WHERE t.class_id = _class_id;

    IF v_slots <> 36 THEN
        RAISE EXCEPTION
            'Incomplete timetable: class % must fill every period Monday to Saturday',
            _class_id;
    END IF;

    -- Class must have every subject assigned.
    SELECT COUNT(*) INTO v_subject_total
    FROM public.subjects;

    SELECT COUNT(*) INTO v_class_subject_total
    FROM public.class_subjects AS cs
    WHERE cs.class_id = _class_id;

    IF v_class_subject_total <> v_subject_total THEN
        RAISE EXCEPTION
            'Class % must have all % subjects assigned',
            _class_id, v_subject_total;
    END IF;

    -- Every used subject must have an assigned teacher.
    SELECT s.subject_name
    INTO v_name
    FROM public.timetable AS t
    JOIN public.subjects AS s
        ON s.id = t.subject_id
    WHERE t.class_id = _class_id
      AND s.teacher_id IS NULL
    LIMIT 1;

    IF FOUND THEN
        RAISE EXCEPTION
            'Subject % has no assigned teacher', v_name;
    END IF;

    -- Every subject of the class must appear in the week.
    SELECT s.subject_name
    INTO v_name
    FROM public.class_subjects AS cs
    JOIN public.subjects AS s
        ON s.id = cs.subject_id
    WHERE cs.class_id = _class_id
      AND NOT EXISTS (
          SELECT 1
          FROM public.timetable AS t
          WHERE t.class_id = cs.class_id
            AND t.subject_id = cs.subject_id
      )
    LIMIT 1;

    IF FOUND THEN
        RAISE EXCEPTION
            'Subject % is not scheduled for class %',
            v_name, _class_id;
    END IF;
END;
$$;


-- 7.2 P1 teacher consistency
-- Same P1 teacher Monday to Saturday for each class.
-- (One subject = one teacher, so same P1 subject.)

CREATE OR REPLACE FUNCTION public.mass_validate_p1_consistency(
    _class_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_p1_subjects INTEGER;
    v_p1_teachers INTEGER;
BEGIN
    SELECT
        COUNT(DISTINCT t.subject_id),
        COUNT(DISTINCT s.teacher_id)
    INTO
        v_p1_subjects,
        v_p1_teachers
    FROM public.timetable AS t
    JOIN public.subjects AS s
        ON s.id = t.subject_id
    WHERE t.class_id = _class_id
      AND t.period_number = 1;

    IF v_p1_subjects > 1 OR v_p1_teachers > 1 THEN
        RAISE EXCEPTION
            'P1 teacher must be the same Monday to Saturday (class %)',
            _class_id;
    END IF;
END;
$$;


-- 7.3 Class Teacher synchronization
-- classes.teacher_id = P1 subject teacher.

CREATE OR REPLACE FUNCTION public.mass_sync_class_teacher(
    _class_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_p1_teacher UUID;
BEGIN
    SELECT s.teacher_id
    INTO v_p1_teacher
    FROM public.timetable AS t
    JOIN public.subjects AS s
        ON s.id = t.subject_id
    WHERE t.class_id = _class_id
      AND t.period_number = 1
    ORDER BY t.day_of_week
    LIMIT 1;

    -- No timetable: leave the existing Class Teacher alone.
    IF NOT FOUND OR v_p1_teacher IS NULL THEN
        RETURN;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.classes AS c
        WHERE c.id = _class_id
          AND c.teacher_id IS DISTINCT FROM v_p1_teacher
    ) THEN
        -- Allow the protection trigger for this update only.
        PERFORM pg_catalog.set_config(
            'mass.class_teacher_sync', 'on', true
        );

        UPDATE public.classes
        SET teacher_id = v_p1_teacher
        WHERE id = _class_id;

        PERFORM pg_catalog.set_config(
            'mass.class_teacher_sync', 'off', true
        );
    END IF;
END;
$$;


-- 7.4 Full check for one class (lock + validate + sync)

CREATE OR REPLACE FUNCTION public.mass_check_class_timetable(
    _class_id UUID
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    -- Validation reads other transactions' committed rows.
    -- That is only reliable in READ COMMITTED mode.
    IF pg_catalog.current_setting('transaction_isolation')
       <> 'read committed'
    THEN
        RAISE EXCEPTION
            'Timetable changes require READ COMMITTED transaction isolation';
    END IF;

    -- One timetable writer per class at commit time.
    PERFORM pg_catalog.pg_advisory_xact_lock(
        60601,
        pg_catalog.hashtext(_class_id::TEXT)
    );

    PERFORM public.mass_validate_timetable_completeness(_class_id);
    PERFORM public.mass_validate_p1_consistency(_class_id);
    PERFORM public.mass_sync_class_teacher(_class_id);
END;
$$;


-- 7.5 Trigger function for timetable changes
-- Handles INSERT, UPDATE (including class change) and DELETE.

CREATE OR REPLACE FUNCTION public.mass_timetable_deferred_check()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN
        PERFORM public.mass_check_class_timetable(OLD.class_id);

    ELSIF TG_OP = 'UPDATE' THEN
        PERFORM public.mass_check_class_timetable(NEW.class_id);

        IF OLD.class_id IS DISTINCT FROM NEW.class_id THEN
            PERFORM public.mass_check_class_timetable(OLD.class_id);
        END IF;

    ELSE
        PERFORM public.mass_check_class_timetable(NEW.class_id);
    END IF;

    RETURN NULL;
END;
$$;

-- Runs at COMMIT, after all rows of a bulk operation exist.
CREATE CONSTRAINT TRIGGER trg_mass_timetable_deferred_check
AFTER INSERT OR UPDATE OR DELETE
ON public.timetable
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
EXECUTE FUNCTION public.mass_timetable_deferred_check();


-- 7.6 Trigger function for subject teacher changes
-- If a subject teacher changes, every class that uses the
-- subject is re-validated and its Class Teacher re-synced.

CREATE OR REPLACE FUNCTION public.mass_subject_deferred_check()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_class_id UUID;
BEGIN
    FOR v_class_id IN
        SELECT DISTINCT t.class_id
        FROM public.timetable AS t
        WHERE t.subject_id = NEW.id
        ORDER BY t.class_id
    LOOP
        PERFORM public.mass_check_class_timetable(v_class_id);
    END LOOP;

    RETURN NULL;
END;
$$;

CREATE CONSTRAINT TRIGGER trg_mass_subject_deferred_check
AFTER UPDATE OF teacher_id
ON public.subjects
DEFERRABLE INITIALLY DEFERRED
FOR EACH ROW
WHEN (OLD.teacher_id IS DISTINCT FROM NEW.teacher_id)
EXECUTE FUNCTION public.mass_subject_deferred_check();


-- =====================================================
-- 8. AUTHORIZATION HELPER FUNCTIONS
-- NOTE: is_teacher_of_class() from Migration 004 is NOT
-- changed. It still means "Class Teacher" only.
-- =====================================================

-- Is the logged-in teacher the teacher of this subject?
CREATE OR REPLACE FUNCTION public.is_teacher_of_subject(
    _subject_id UUID
)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.subjects s
        WHERE s.id = _subject_id
          AND s.teacher_id = (SELECT auth.uid())
          AND public.is_teacher()
    );
$$;


-- Does the logged-in teacher teach a subject assigned
-- to this class? (Subject-teacher access only.)
CREATE OR REPLACE FUNCTION public.is_subject_teacher_of_class(
    _class_id UUID
)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.class_subjects cs
        JOIN public.subjects s
          ON s.id = cs.subject_id
        WHERE cs.class_id = _class_id
          AND s.teacher_id = (SELECT auth.uid())
          AND public.is_teacher()
    );
$$;


-- Does the logged-in student belong to a class that
-- has this subject?
CREATE OR REPLACE FUNCTION public.is_student_of_subject(
    _subject_id UUID
)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.class_subjects cs
        WHERE cs.subject_id = _subject_id
          AND public.is_student_in_class(cs.class_id)
    );
$$;


-- Is the logged-in teacher the CLASS TEACHER of the
-- student's current class? (Full student profile access.)
CREATE OR REPLACE FUNCTION public.is_teacher_of_student(
    _student_id UUID
)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.enrollments e
        JOIN public.classes c
          ON c.id = e.class_id
        WHERE e.student_id = _student_id
          AND e.is_current = TRUE
          AND c.teacher_id = (SELECT auth.uid())
          AND public.is_teacher()
    );
$$;


-- =====================================================
-- 9. LIMITED ROSTER RPC FOR SUBJECT TEACHERS
-- Returns ONLY: roll number, student name, class, section.
-- No father name, DOB, gender, contact, address,
-- photos, OTP data or internal IDs.
-- =====================================================

CREATE OR REPLACE FUNCTION public.get_subject_class_roster(
    _class_id UUID
)
RETURNS TABLE (
    out_roll_number TEXT,
    out_student_name TEXT,
    out_class_name TEXT,
    out_section TEXT
)
LANGUAGE plpgsql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    IF NOT public.is_subject_teacher_of_class(_class_id) THEN
        RAISE EXCEPTION
            'Not authorized to view this class roster';
    END IF;

    RETURN QUERY
    SELECT
        e.roll_number,
        s.full_name,
        c.class_name,
        c.section
    FROM public.enrollments AS e
    JOIN public.students AS s
        ON s.id = e.student_id
    JOIN public.classes AS c
        ON c.id = e.class_id
    WHERE e.class_id = _class_id
      AND e.is_current = TRUE
      AND s.is_active = TRUE
    ORDER BY
        pg_catalog.length(e.roll_number),
        e.roll_number;
END;
$$;


-- =====================================================
-- 10. ROW LEVEL SECURITY
-- =====================================================

ALTER TABLE public.subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.class_subjects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.timetable ENABLE ROW LEVEL SECURITY;


-- 10.1 Remove over-broad Migration 004 policies.
-- PostgreSQL permissive policies combine with OR, so the
-- old "any teacher" policies MUST be dropped; adding new
-- narrower policies alone would not block them.

DROP POLICY IF EXISTS "Teachers can create assigned classes"
ON public.classes;

DROP POLICY IF EXISTS "Teachers can update assigned classes"
ON public.classes;

DROP POLICY IF EXISTS "Teachers can view student records"
ON public.students;

DROP POLICY IF EXISTS "Teachers can update student records"
ON public.students;

DROP POLICY IF EXISTS "Teachers can view enrollments"
ON public.enrollments;

DROP POLICY IF EXISTS "Teachers can update enrollments"
ON public.enrollments;

DROP POLICY IF EXISTS "Teachers can view reference photo history"
ON public.student_reference_photos;

DROP POLICY IF EXISTS "Teachers can add reference photos"
ON public.student_reference_photos;

DROP POLICY IF EXISTS "Teachers can update reference photo history"
ON public.student_reference_photos;

DROP POLICY IF EXISTS "Teachers can view student OTP status"
ON public.student_auth_otps;


-- 10.2 Classes: subject teachers can see the classes they teach
-- (Class Teacher and Student policies from 004 remain.)

CREATE POLICY "Subject teachers can view taught classes"
ON public.classes
FOR SELECT
TO authenticated
USING (
    public.is_subject_teacher_of_class(id)
);


-- 10.3 Students: Class Teacher only (full profile)

CREATE POLICY "Class teachers can view their student profiles"
ON public.students
FOR SELECT
TO authenticated
USING (
    public.is_teacher_of_student(id)
);

CREATE POLICY "Class teachers can update their student profiles"
ON public.students
FOR UPDATE
TO authenticated
USING (
    public.is_teacher_of_student(id)
)
WITH CHECK (
    public.is_teacher_of_student(id)
);


-- 10.4 Enrollments: Class Teacher only

CREATE POLICY "Class teachers can view class enrollments"
ON public.enrollments
FOR SELECT
TO authenticated
USING (
    public.is_teacher_of_class(class_id)
);

CREATE POLICY "Class teachers can update class enrollments"
ON public.enrollments
FOR UPDATE
TO authenticated
USING (
    public.is_teacher_of_class(class_id)
)
WITH CHECK (
    public.is_teacher_of_class(class_id)
);


-- 10.5 Reference photos: Class Teacher only

CREATE POLICY "Class teachers can view reference photos"
ON public.student_reference_photos
FOR SELECT
TO authenticated
USING (
    public.is_teacher_of_student(student_id)
);

CREATE POLICY "Class teachers can add reference photos"
ON public.student_reference_photos
FOR INSERT
TO authenticated
WITH CHECK (
    public.is_teacher_of_student(student_id)
    AND uploaded_by = (SELECT auth.uid())
);

CREATE POLICY "Class teachers can update reference photos"
ON public.student_reference_photos
FOR UPDATE
TO authenticated
USING (
    public.is_teacher_of_student(student_id)
)
WITH CHECK (
    public.is_teacher_of_student(student_id)
);


-- 10.6 OTP metadata: Class Teacher only

CREATE POLICY "Class teachers can view student OTP status"
ON public.student_auth_otps
FOR SELECT
TO authenticated
USING (
    public.is_teacher_of_student(student_id)
);


-- 10.7 Subjects

CREATE POLICY "Teachers can view subjects"
ON public.subjects
FOR SELECT
TO authenticated
USING (
    public.is_teacher()
);

CREATE POLICY "Students can view subjects of their classes"
ON public.subjects
FOR SELECT
TO authenticated
USING (
    public.is_student_of_subject(id)
);


-- 10.8 Class subjects
-- (Helper functions are SECURITY DEFINER to avoid policy
--  recursion between subjects and class_subjects.)

CREATE POLICY "Teachers can view related class subjects"
ON public.class_subjects
FOR SELECT
TO authenticated
USING (
    public.is_teacher_of_class(class_id)
    OR public.is_teacher_of_subject(subject_id)
);

CREATE POLICY "Students can view their class subjects"
ON public.class_subjects
FOR SELECT
TO authenticated
USING (
    public.is_student_in_class(class_id)
);


-- 10.9 Timetable
-- Class Teacher sees the whole class timetable.
-- Subject teacher sees only the periods of their subject.
-- Student sees only their own class timetable.

CREATE POLICY "Teachers can view related timetable"
ON public.timetable
FOR SELECT
TO authenticated
USING (
    public.is_teacher_of_class(class_id)
    OR public.is_teacher_of_subject(subject_id)
);

CREATE POLICY "Students can view own class timetable"
ON public.timetable
FOR SELECT
TO authenticated
USING (
    public.is_student_in_class(class_id)
);


-- =====================================================
-- 11. TABLE PERMISSIONS (GRANTS)
-- Supabase may grant broad default privileges on new
-- tables (including DELETE and TRUNCATE, which ignore RLS).
-- Everything is reset, then exactly what is needed is
-- granted again.
-- =====================================================

-- 11.1 New tables: read-only for logged-in users.
-- All writes happen through trusted administrative
-- operations (SQL / service_role).

REVOKE ALL ON TABLE public.subjects
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON TABLE public.class_subjects
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON TABLE public.timetable
FROM PUBLIC, anon, authenticated;

GRANT SELECT ON public.subjects TO authenticated;
GRANT SELECT ON public.class_subjects TO authenticated;
GRANT SELECT ON public.timetable TO authenticated;


-- 11.2 Existing tables: reset, then restore the grants of
-- Migration 004, with the tightening described inline.

REVOKE ALL ON TABLE public.profiles
FROM PUBLIC, anon, authenticated;

GRANT SELECT ON public.profiles TO authenticated;
GRANT UPDATE (full_name) ON public.profiles TO authenticated;


-- Classes: Class Teacher is now controlled by the timetable,
-- and the six classes are created by administrators.
-- Direct INSERT/UPDATE by app users is removed.
REVOKE ALL ON TABLE public.classes
FROM PUBLIC, anon, authenticated;

GRANT SELECT ON public.classes TO authenticated;


-- Students: Class Teachers may edit personal details only.
-- Identity columns (id, user_id, permanent ID parts,
-- created_at) cannot be changed from the app.
REVOKE ALL ON TABLE public.students
FROM PUBLIC, anon, authenticated;

GRANT SELECT ON public.students TO authenticated;

GRANT UPDATE (
    full_name,
    father_name,
    date_of_birth,
    gender,
    parent_contact_number,
    home_address,
    admission_date,
    is_active
)
ON public.students
TO authenticated;


-- Enrollments: only roll number and current flag are editable.
REVOKE ALL ON TABLE public.enrollments
FROM PUBLIC, anon, authenticated;

GRANT SELECT ON public.enrollments TO authenticated;

GRANT UPDATE (roll_number, is_current)
ON public.enrollments
TO authenticated;


-- Student ID counters: unchanged (read only).
REVOKE ALL ON TABLE public.student_id_counters
FROM PUBLIC, anon, authenticated;

GRANT SELECT ON public.student_id_counters TO authenticated;


-- Attendance model: unchanged from Migration 004.
REVOKE ALL ON TABLE public.attendance_sessions
FROM PUBLIC, anon, authenticated;

GRANT SELECT, INSERT, UPDATE
ON public.attendance_sessions
TO authenticated;


REVOKE ALL ON TABLE public.attendance
FROM PUBLIC, anon, authenticated;

GRANT SELECT, INSERT ON public.attendance TO authenticated;

GRANT UPDATE (
    status,
    review_status,
    selfie_path,
    submitted_at,
    reviewed_by,
    reviewed_at
)
ON public.attendance
TO authenticated;


REVOKE ALL ON TABLE public.leave_requests
FROM PUBLIC, anon, authenticated;

GRANT SELECT, INSERT ON public.leave_requests TO authenticated;

GRANT UPDATE (
    request_status,
    reviewed_by,
    reviewed_at
)
ON public.leave_requests
TO authenticated;


REVOKE ALL ON TABLE public.attendance_corrections
FROM PUBLIC, anon, authenticated;

GRANT SELECT, INSERT
ON public.attendance_corrections
TO authenticated;


-- Reference photos: history is kept; only the "current"
-- flag may change.
REVOKE ALL ON TABLE public.student_reference_photos
FROM PUBLIC, anon, authenticated;

GRANT SELECT, INSERT
ON public.student_reference_photos
TO authenticated;

GRANT UPDATE (is_current)
ON public.student_reference_photos
TO authenticated;


-- OTP metadata only (otp_hash and failed_attempts excluded),
-- exactly as in Migration 004.
REVOKE ALL ON TABLE public.student_auth_otps
FROM PUBLIC, anon, authenticated;

GRANT SELECT (
    id,
    student_id,
    otp_type,
    expires_at,
    used_at,
    created_by,
    created_at
)
ON public.student_auth_otps
TO authenticated;


-- =====================================================
-- 12. FUNCTION PERMISSIONS
-- =====================================================

-- 12.1 Internal trigger / validation functions:
-- not callable by any API role.

REVOKE ALL ON FUNCTION public.validate_mass_subject_teacher()
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.protect_mass_teacher_role()
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.protect_mass_class_teacher()
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.mass_validate_timetable_completeness(UUID)
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.mass_validate_p1_consistency(UUID)
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.mass_sync_class_teacher(UUID)
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.mass_check_class_timetable(UUID)
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.mass_timetable_deferred_check()
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.mass_subject_deferred_check()
FROM PUBLIC, anon, authenticated;


-- 12.2 New authorization helpers and roster RPC:
-- logged-in users only.

REVOKE ALL ON FUNCTION public.is_teacher_of_subject(UUID)
FROM PUBLIC, anon;

REVOKE ALL ON FUNCTION public.is_subject_teacher_of_class(UUID)
FROM PUBLIC, anon;

REVOKE ALL ON FUNCTION public.is_student_of_subject(UUID)
FROM PUBLIC, anon;

REVOKE ALL ON FUNCTION public.is_teacher_of_student(UUID)
FROM PUBLIC, anon;

REVOKE ALL ON FUNCTION public.get_subject_class_roster(UUID)
FROM PUBLIC, anon;

GRANT EXECUTE ON FUNCTION public.is_teacher_of_subject(UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.is_subject_teacher_of_class(UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.is_student_of_subject(UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.is_teacher_of_student(UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.get_subject_class_roster(UUID)
TO authenticated;


-- 12.3 Migration 004 helpers: remove anon execution
-- (Migration 004 revoked only PUBLIC). Semantics unchanged.

REVOKE ALL ON FUNCTION public.is_teacher()
FROM anon;

REVOKE ALL ON FUNCTION public.is_student_owner(UUID)
FROM anon;

REVOKE ALL ON FUNCTION public.is_teacher_of_class(UUID)
FROM anon;

REVOKE ALL ON FUNCTION public.is_student_in_class(UUID)
FROM anon;

REVOKE ALL ON FUNCTION public.is_teacher_of_enrollment(UUID)
FROM anon;

REVOKE ALL ON FUNCTION public.is_teacher_of_attendance(UUID)
FROM anon;


-- =====================================================
-- 13. ADMINISTRATIVE SETUP FUNCTIONS
-- These run only AFTER real teacher profiles and class
-- records exist. They never invent UUIDs: every ID is read
-- from the real database. They can be executed only by
-- the database owner / service_role (not by app users).
-- =====================================================

-- 13.1 Find the six real classes (codes 01-06) of an
-- academic year. Fails clearly if any is missing or
-- ambiguous.

CREATE OR REPLACE FUNCTION public.mass_resolve_setup_classes(
    _academic_year TEXT
)
RETURNS TABLE (
    out_class_code TEXT,
    out_class_id UUID
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_code TEXT;
    v_ids UUID[];
    v_missing TEXT := '';
    v_ambiguous TEXT := '';
    v_codes TEXT[] := ARRAY[]::TEXT[];
    v_class_ids UUID[] := ARRAY[]::UUID[];
    v_index INTEGER;
BEGIN
    IF (SELECT auth.uid()) IS NOT NULL THEN
        RAISE EXCEPTION 'Administrative setup function';
    END IF;

    IF _academic_year IS NULL
       OR _academic_year !~ '^[0-9]{4}-[0-9]{4}$'
    THEN
        RAISE EXCEPTION
            'Academic year must use YYYY-YYYY format';
    END IF;

    FOR v_code IN
        SELECT pg_catalog.lpad(g::TEXT, 2, '0')
        FROM pg_catalog.generate_series(1, 6) AS g
        ORDER BY g
    LOOP
        SELECT pg_catalog.array_agg(c.id)
        INTO v_ids
        FROM public.classes AS c
        WHERE c.class_name = v_code
          AND c.academic_year = _academic_year;

        IF v_ids IS NULL THEN
            v_missing := v_missing || ' ' || v_code;
        ELSIF pg_catalog.cardinality(v_ids) > 1 THEN
            v_ambiguous := v_ambiguous || ' ' || v_code;
        ELSE
            v_codes := pg_catalog.array_append(v_codes, v_code);
            v_class_ids := pg_catalog.array_append(
                v_class_ids, v_ids[1]
            );
        END IF;
    END LOOP;

    IF v_missing <> '' THEN
        RAISE EXCEPTION
            'Missing classes for academic year %:%',
            _academic_year, v_missing;
    END IF;

    IF v_ambiguous <> '' THEN
        RAISE EXCEPTION
            'More than one section found for class codes:%. Manual review required.',
            v_ambiguous;
    END IF;

    FOR v_index IN 1 .. 6 LOOP
        out_class_code := v_codes[v_index];
        out_class_id := v_class_ids[v_index];
        RETURN NEXT;
    END LOOP;
END;
$$;


-- 13.2 Assign the six approved teachers to their subjects.
-- Teachers are found by exact full name among profiles
-- with role = 'teacher'.

CREATE OR REPLACE FUNCTION public.mass_setup_subject_teachers()
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_rec RECORD;
    v_count INTEGER;
    v_id UUID;
    v_missing TEXT := '';
    v_ids JSONB := '{}'::JSONB;
    v_subject_total INTEGER;
BEGIN
    IF (SELECT auth.uid()) IS NOT NULL THEN
        RAISE EXCEPTION 'Administrative setup function';
    END IF;

    SELECT COUNT(*)
    INTO v_subject_total
    FROM public.subjects AS s
    WHERE s.subject_name IN (
        'English', 'Urdu', 'Mathematics',
        'Science', 'Islamiat', 'Social Studies'
    );

    IF v_subject_total <> 6 THEN
        RAISE EXCEPTION
            'All six subjects must exist before teachers are assigned';
    END IF;

    FOR v_rec IN
        SELECT a.subject_name, a.teacher_name
        FROM (
            VALUES
                ('English',        'Muhammad Ahmed'),
                ('Urdu',           'Muhammad Usman'),
                ('Mathematics',    'Ali Hassan'),
                ('Science',        'Bilal Ahmad'),
                ('Islamiat',       'Muhammad Hamza'),
                ('Social Studies', 'Salman Raza')
        ) AS a (subject_name, teacher_name)
    LOOP
        SELECT COUNT(*)
        INTO v_count
        FROM public.profiles AS p
        WHERE p.role = 'teacher'
          AND pg_catalog.lower(pg_catalog.btrim(p.full_name))
              = pg_catalog.lower(v_rec.teacher_name);

        IF v_count = 0 THEN
            v_missing := v_missing
                || ' [' || v_rec.teacher_name || ']';
            CONTINUE;
        END IF;

        IF v_count > 1 THEN
            RAISE EXCEPTION
                'More than one teacher profile is named %. Manual review required.',
                v_rec.teacher_name;
        END IF;

        SELECT p.id
        INTO v_id
        FROM public.profiles AS p
        WHERE p.role = 'teacher'
          AND pg_catalog.lower(pg_catalog.btrim(p.full_name))
              = pg_catalog.lower(v_rec.teacher_name);

        v_ids := v_ids || pg_catalog.jsonb_build_object(
            v_rec.subject_name, v_id
        );
    END LOOP;

    IF v_missing <> '' THEN
        RAISE EXCEPTION
            'Teacher profiles not found (role must be teacher):%',
            v_missing;
    END IF;

    -- One statement, so teacher swaps are checked together.
    UPDATE public.subjects AS s
    SET teacher_id = (v_ids ->> s.subject_name)::UUID
    WHERE (v_ids ->> s.subject_name) IS NOT NULL;
END;
$$;


-- 13.3 Assign all six subjects to each of the six classes.

CREATE OR REPLACE FUNCTION public.mass_setup_class_subjects(
    _academic_year TEXT
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    IF (SELECT auth.uid()) IS NOT NULL THEN
        RAISE EXCEPTION 'Administrative setup function';
    END IF;

    IF (SELECT COUNT(*) FROM public.subjects) <> 6 THEN
        RAISE EXCEPTION 'Exactly six subjects are required';
    END IF;

    INSERT INTO public.class_subjects (class_id, subject_id)
    SELECT r.out_class_id, s.id
    FROM public.mass_resolve_setup_classes(_academic_year) AS r
    CROSS JOIN public.subjects AS s
    ON CONFLICT (class_id, subject_id) DO NOTHING;
END;
$$;


-- 13.4 Create the approved rotating weekly timetable
-- (6 classes x 6 days x 6 periods = 216 rows).
-- Never overwrites existing timetable rows.

CREATE OR REPLACE FUNCTION public.mass_setup_weekly_timetable(
    _academic_year TEXT
)
RETURNS INTEGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_inserted INTEGER;
BEGIN
    IF (SELECT auth.uid()) IS NOT NULL THEN
        RAISE EXCEPTION 'Administrative setup function';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.subjects AS s
        WHERE s.teacher_id IS NULL
    ) THEN
        RAISE EXCEPTION
            'Every subject needs an assigned teacher. Run mass_setup_subject_teachers() first.';
    END IF;

    IF (
        SELECT COUNT(*)
        FROM public.class_subjects AS cs
        JOIN public.mass_resolve_setup_classes(_academic_year) AS r
          ON r.out_class_id = cs.class_id
    ) <> 36 THEN
        RAISE EXCEPTION
            'Every class needs all six subjects. Run mass_setup_class_subjects() first.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.timetable AS t
        JOIN public.mass_resolve_setup_classes(_academic_year) AS r
          ON r.out_class_id = t.class_id
    ) THEN
        RAISE EXCEPTION
            'Timetable rows already exist for these classes. Setup never overwrites them.';
    END IF;

    -- Subject index = ((class_no - 1) + (period_no - 1)) mod 6 + 1
    -- Class 1: English, Urdu, Mathematics, Science, Islamiat, Social Studies
    -- Class 2 starts at Urdu ... Class 6 starts at Social Studies.
    INSERT INTO public.timetable (
        class_id,
        subject_id,
        day_of_week,
        period_number,
        start_time,
        end_time
    )
    SELECT
        r.out_class_id,
        s.id,
        days.day_no,
        periods.period_no,
        pg_catalog.make_time(7 + periods.period_no, 0, 0),
        pg_catalog.make_time(8 + periods.period_no, 0, 0)
    FROM public.mass_resolve_setup_classes(_academic_year) AS r
    CROSS JOIN pg_catalog.generate_series(1, 6) AS days (day_no)
    CROSS JOIN pg_catalog.generate_series(1, 6) AS periods (period_no)
    JOIN (
        VALUES
            (1, 'English'),
            (2, 'Urdu'),
            (3, 'Mathematics'),
            (4, 'Science'),
            (5, 'Islamiat'),
            (6, 'Social Studies')
    ) AS o (idx, subject_name)
      ON o.idx = (
          ((r.out_class_code::INTEGER - 1) + (periods.period_no - 1)) % 6
      ) + 1
    JOIN public.subjects AS s
      ON s.subject_name = o.subject_name;

    GET DIAGNOSTICS v_inserted = ROW_COUNT;

    IF v_inserted <> 216 THEN
        RAISE EXCEPTION
            'Expected 216 timetable rows but prepared %', v_inserted;
    END IF;

    RETURN v_inserted;
END;
$$;


-- 13.5 One-call setup: teachers -> class subjects -> timetable.
-- Completeness, P1 consistency and Class Teacher sync are
-- verified by the deferred triggers when the call commits.
-- Run it only ONCE.

CREATE OR REPLACE FUNCTION public.mass_setup_school_timetable(
    _academic_year TEXT
)
RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_rows INTEGER;
BEGIN
    IF (SELECT auth.uid()) IS NOT NULL THEN
        RAISE EXCEPTION 'Administrative setup function';
    END IF;

    PERFORM public.mass_setup_subject_teachers();
    PERFORM public.mass_setup_class_subjects(_academic_year);
    v_rows := public.mass_setup_weekly_timetable(_academic_year);

    RETURN 'MASS setup prepared: 6 subject teachers, 36 class-subject links, '
        || v_rows::TEXT
        || ' timetable rows for academic year '
        || _academic_year;
END;
$$;


-- Setup functions: database owner and service_role only.

REVOKE ALL ON FUNCTION public.mass_resolve_setup_classes(TEXT)
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.mass_setup_subject_teachers()
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.mass_setup_class_subjects(TEXT)
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.mass_setup_weekly_timetable(TEXT)
FROM PUBLIC, anon, authenticated;

REVOKE ALL ON FUNCTION public.mass_setup_school_timetable(TEXT)
FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION public.mass_setup_school_timetable(TEXT)
TO service_role;


-- =====================================================
-- 14. MIGRATION SELF-CHECK
-- If any security expectation fails, the whole migration
-- is rolled back instead of leaving a weak database.
-- =====================================================

DO $$
DECLARE
    v_table TEXT;
    v_bad_policies INTEGER;
BEGIN
    IF (SELECT COUNT(*) FROM public.subjects) <> 6 THEN
        RAISE EXCEPTION 'Self-check failed: six subjects expected';
    END IF;

    -- RLS enabled on the three new tables.
    IF EXISTS (
        SELECT 1
        FROM pg_catalog.pg_class AS c
        WHERE c.oid IN (
            'public.subjects'::REGCLASS,
            'public.class_subjects'::REGCLASS,
            'public.timetable'::REGCLASS
        )
        AND c.relrowsecurity = FALSE
    ) THEN
        RAISE EXCEPTION 'Self-check failed: RLS not enabled';
    END IF;

    FOREACH v_table IN ARRAY ARRAY[
        'public.profiles',
        'public.classes',
        'public.students',
        'public.enrollments',
        'public.student_id_counters',
        'public.attendance_sessions',
        'public.attendance',
        'public.leave_requests',
        'public.attendance_corrections',
        'public.student_reference_photos',
        'public.student_auth_otps',
        'public.subjects',
        'public.class_subjects',
        'public.timetable'
    ]
    LOOP
        -- anon must have no access of any kind.
        IF pg_catalog.has_any_column_privilege(
               'anon', v_table, 'SELECT,INSERT,UPDATE,REFERENCES'
           )
           OR pg_catalog.has_table_privilege(
               'anon', v_table, 'DELETE,TRUNCATE,TRIGGER'
           )
        THEN
            RAISE EXCEPTION
                'Self-check failed: anon has access to %', v_table;
        END IF;

        -- authenticated must never DELETE / TRUNCATE.
        IF pg_catalog.has_table_privilege(
               'authenticated', v_table,
               'DELETE,TRUNCATE,TRIGGER,REFERENCES'
           )
        THEN
            RAISE EXCEPTION
                'Self-check failed: authenticated has excess rights on %',
                v_table;
        END IF;
    END LOOP;

    -- New tables: authenticated is read-only.
    IF pg_catalog.has_any_column_privilege(
           'authenticated', 'public.subjects', 'INSERT,UPDATE'
       )
       OR pg_catalog.has_any_column_privilege(
           'authenticated', 'public.class_subjects', 'INSERT,UPDATE'
       )
       OR pg_catalog.has_any_column_privilege(
           'authenticated', 'public.timetable', 'INSERT,UPDATE'
       )
    THEN
        RAISE EXCEPTION
            'Self-check failed: authenticated can write subjects/timetable';
    END IF;

    -- No "any teacher" policy may remain on private student tables.
    SELECT COUNT(*)
    INTO v_bad_policies
    FROM pg_catalog.pg_policies AS p
    WHERE p.schemaname = 'public'
      AND p.tablename IN (
          'classes',
          'students',
          'enrollments',
          'student_reference_photos',
          'student_auth_otps'
      )
      AND (
          COALESCE(p.qual, '') LIKE '%is_teacher()%'
          OR COALESCE(p.with_check, '') LIKE '%is_teacher()%'
      );

    IF v_bad_policies <> 0 THEN
        RAISE EXCEPTION
            'Self-check failed: broad teacher policy still exists';
    END IF;

    -- Function execution: no anon, no PUBLIC.
    IF pg_catalog.has_function_privilege(
           'anon',
           'public.get_subject_class_roster(uuid)',
           'EXECUTE'
       )
       OR pg_catalog.has_function_privilege(
           'authenticated',
           'public.mass_setup_school_timetable(text)',
           'EXECUTE'
       )
       OR pg_catalog.has_function_privilege(
           'authenticated',
           'public.mass_check_class_timetable(uuid)',
           'EXECUTE'
       )
    THEN
        RAISE EXCEPTION
            'Self-check failed: function permissions are too open';
    END IF;
END;
$$;


-- =====================================================
-- END OF MASS MIGRATION 006
-- =====================================================

/*
====================================================
FILE SUMMARY: Migration 006 — Subjects & Timetable

Includes:
1. subjects (six subjects, one unique teacher each),
   class_subjects and timetable tables.
2. Monday-Saturday, six periods, approved timings.
3. Deferred, lock-protected timetable validation:
   36 entries per class, P1 consistency, teacher
   conflicts, automatic Class Teacher sync.
4. Subject-teacher role validation.
5. Limited roster RPC for subject teachers.
6. RLS: Class Teacher gets full student access;
   subject teachers get roster RPC only; students see
   only their own class.
7. Removal of over-broad Migration 004 teacher policies
   and unsafe default table/function privileges.
8. Admin setup functions (run after real teacher and
   class records exist).

Purpose:
Secure subject, timetable and Class Teacher foundation
for MASS without changing Migrations 001-005 files.
====================================================
*/