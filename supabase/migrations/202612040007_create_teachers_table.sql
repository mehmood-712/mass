
-- =====================================================
-- MASS MIGRATION 007
-- Teachers Primary Table
-- Profiles Secondary Display Synchronization
-- =====================================================


-- =====================================================
-- 1. TEACHERS PRIMARY TABLE
-- =====================================================

CREATE TABLE public.teachers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Link with existing Auth/Profile account
    user_id UUID NOT NULL UNIQUE
        REFERENCES public.profiles(id)
        ON DELETE CASCADE,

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
        CHECK (BTRIM(teacher_name) <> ''),

    CONSTRAINT teachers_email_check
        CHECK (BTRIM(email) <> ''),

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


-- Prevent duplicate teacher emails
CREATE UNIQUE INDEX teachers_email_unique
ON public.teachers (LOWER(email));


-- =====================================================
-- 2. ENABLE ROW LEVEL SECURITY
-- =====================================================

ALTER TABLE public.teachers ENABLE ROW LEVEL SECURITY;


-- =====================================================
-- 3. SYNC TEACHER PRIMARY DATA TO PROFILES
-- =====================================================

CREATE OR REPLACE FUNCTION public.sync_teacher_to_profile()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN

    UPDATE public.profiles
    SET
        full_name = NEW.teacher_name,
        email = NEW.email,
        role = NEW.role
    WHERE id = NEW.user_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Matching profile not found for teacher account.';
    END IF;

    RETURN NEW;

END;
$$;


-- =====================================================
-- 4. AUTOMATIC PROFILE SYNCHRONIZATION TRIGGER
-- =====================================================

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
