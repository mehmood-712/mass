-- =====================================================
-- MASS MIGRATION 007
-- Teachers Primary Table
-- Optional Auth Account Link & Profiles Secondary Sync
-- =====================================================


-- =====================================================
-- 1. TEACHERS PRIMARY TABLE
-- =====================================================

CREATE TABLE public.teachers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Optional Supabase Auth user link; NULL until linked.
    -- Teacher records can be created/imported without a
    -- pre-existing Auth account or profiles record.
    user_id UUID UNIQUE
        REFERENCES auth.users(id)
        ON DELETE SET NULL,

    -- Teacher's primary information
    teacher_name TEXT NOT NULL,
    email TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'teacher',

    phone_number TEXT,
    date_of_birth DATE,
    gender TEXT,
    qualification TEXT,
    specialization TEXT,
    joining_date DATE,
    employment_type TEXT,
    home_address TEXT,

    emergency_contact_name TEXT,
    emergency_contact_number TEXT,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    -- Validation constraints
    CONSTRAINT teachers_name_check
        CHECK (
            BTRIM(teacher_name) <> ''
            AND teacher_name = BTRIM(teacher_name)
        ),

    CONSTRAINT teachers_email_check
        CHECK (
            BTRIM(email) <> ''
            AND email = BTRIM(email)
            AND LOWER(email) LIKE '%@mass.com'
        ),

    CONSTRAINT teachers_role_check
        CHECK (role = 'teacher'),

    CONSTRAINT teachers_gender_check
        CHECK (
            gender IS NULL
            OR gender IN ('male', 'female', 'other')
        ),

    CONSTRAINT teachers_employment_type_check
        CHECK (
            employment_type IS NULL
            OR employment_type IN (
                'permanent',
                'contract',
                'visiting'
            )
        )
);


-- Prevent duplicate teacher emails (case-insensitive)
CREATE UNIQUE INDEX teachers_email_unique
ON public.teachers (LOWER(email));


-- =====================================================
-- 2. ENABLE ROW LEVEL SECURITY & PERMISSIONS
-- =====================================================

ALTER TABLE public.teachers ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.teachers
FROM PUBLIC, anon, authenticated;

GRANT SELECT ON TABLE public.teachers
TO authenticated;

GRANT UPDATE (
    teacher_name,
    phone_number,
    date_of_birth,
    gender,
    qualification,
    specialization,
    joining_date,
    employment_type,
    home_address,
    emergency_contact_name,
    emergency_contact_number
)
ON TABLE public.teachers
TO authenticated;

CREATE POLICY "Teachers can view own teacher record"
ON public.teachers
FOR SELECT
TO authenticated
USING (
    user_id = (SELECT auth.uid())
);

CREATE POLICY "Teachers can view active teachers for timetable/classes"
ON public.teachers
FOR SELECT
TO authenticated
USING (
    is_active = TRUE
    AND public.is_teacher()
);

CREATE POLICY "Teachers can update own non-identity fields"
ON public.teachers
FOR UPDATE
TO authenticated
USING (
    user_id = (SELECT auth.uid())
    AND is_active = TRUE
)
WITH CHECK (
    user_id = (SELECT auth.uid())
    AND is_active = TRUE
    AND role = 'teacher'
);


-- =====================================================
-- 3. SYNC LINKED TEACHER TO SECONDARY PROFILES TABLE
-- Never fails when user_id is NULL (e.g., CSV import).
-- =====================================================

CREATE OR REPLACE FUNCTION public.sync_teacher_to_profile()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    IF NEW.user_id IS NULL THEN
        RETURN NEW;
    END IF;

    UPDATE public.profiles
    SET
        full_name = NEW.teacher_name,
        email = NEW.email,
        role = NEW.role
    WHERE id = NEW.user_id;

    RETURN NEW;
END;
$$;


-- =====================================================
-- 4. AUTOMATIC PROFILE SYNCHRONIZATION TRIGGER
-- =====================================================

DROP TRIGGER IF EXISTS sync_teacher_profile_trigger
ON public.teachers;

CREATE TRIGGER sync_teacher_profile_trigger
AFTER INSERT OR UPDATE OF
    teacher_name,
    email,
    role,
    user_id
ON public.teachers
FOR EACH ROW
EXECUTE FUNCTION public.sync_teacher_to_profile();


-- =====================================================
-- END MIGRATION 007
-- =====================================================