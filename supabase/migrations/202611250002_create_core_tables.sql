
-- =====================================================
-- MASS MIGRATION 002
-- Create Core Tables and Supporting Workflow Tables
-- =====================================================


-- =====================================================
-- 1. PRESERVE LEGACY STUDENTS TABLE
-- =====================================================

DO $$
BEGIN
    IF to_regclass('public.students_legacy') IS NULL
       AND to_regclass('public.students') IS NOT NULL THEN

        ALTER TABLE public.students RENAME TO students_legacy;

    ELSIF to_regclass('public.students_legacy') IS NOT NULL
          AND to_regclass('public.students') IS NOT NULL THEN

        RAISE EXCEPTION
        'Both students and students_legacy tables exist. Manual review required.';

    ELSE
        RAISE NOTICE
        'Legacy students table already preserved or not present.';
    END IF;
END;
$$;


-- =====================================================
-- 2. CLASSES
-- =====================================================

CREATE TABLE public.classes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    class_name TEXT NOT NULL,
    section TEXT NOT NULL,
    academic_year TEXT NOT NULL,

    teacher_id UUID NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);


-- =====================================================
-- 3. STUDENTS
-- =====================================================

CREATE TABLE public.students (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    -- Linked MASS login account; NULL before activation
    user_id UUID,

    -- Permanent ID generated once during admission
    permanent_student_id TEXT NOT NULL UNIQUE,

    -- Permanent ID components
    school_code TEXT NOT NULL DEFAULT '01',
    initial_admission_class TEXT NOT NULL,
    initial_enrollment_year INTEGER NOT NULL,
    student_sequence_number INTEGER NOT NULL,

    -- Personal information
    full_name TEXT NOT NULL,
    father_name TEXT NOT NULL,
    date_of_birth DATE NOT NULL,
    gender TEXT NOT NULL,

    -- Contact and admission information
    parent_contact_number TEXT NOT NULL,
    home_address TEXT NOT NULL,
    admission_date DATE NOT NULL,

    -- Student record availability
    is_active BOOLEAN NOT NULL DEFAULT true,

    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);


-- =====================================================
-- 4. ENROLLMENTS
-- =====================================================

CREATE TABLE public.enrollments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    student_id UUID NOT NULL,
    class_id UUID NOT NULL,

    academic_year TEXT NOT NULL,

    -- Stored as TEXT to allow future roll-number formats
    roll_number TEXT NOT NULL,

    -- Only one current enrollment per student
    is_current BOOLEAN NOT NULL DEFAULT true,

    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);


-- =====================================================
-- 5. STUDENT ID SEQUENCE COUNTERS
-- =====================================================

CREATE TABLE public.student_id_counters (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    admission_class TEXT NOT NULL,
    enrollment_year INTEGER NOT NULL,

    -- Last allocated sequence number
    last_sequence_number INTEGER NOT NULL DEFAULT 0
);


-- =====================================================
-- 6. ATTENDANCE SESSIONS
-- =====================================================

CREATE TABLE public.attendance_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    class_id UUID NOT NULL,
    academic_year TEXT NOT NULL,
    attendance_date DATE NOT NULL,

    -- Teacher who starts the attendance session
    started_by UUID NOT NULL,

    started_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    -- Teacher manually opens the submission period
    first_submission_at TIMESTAMPTZ,

    -- Last time students can submit their selfies
    deadline_at TIMESTAMPTZ NOT NULL,

    -- Set when backend finalizes the session
    finalized_at TIMESTAMPTZ,

    session_status TEXT NOT NULL DEFAULT 'open'
);


-- =====================================================
-- 7. ATTENDANCE
-- =====================================================

CREATE TABLE public.attendance (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    student_id UUID NOT NULL,
    enrollment_id UUID NOT NULL,
    session_id UUID,

    attendance_date DATE NOT NULL,

    -- Final attendance result:
    -- present / absent / leave
    -- NULL until attendance is finalized or reviewed
    status TEXT,

    -- Daily selfie, separate from reference photo
    selfie_path TEXT,
    submitted_at TIMESTAMPTZ,

    -- Selfie review workflow
    review_status TEXT NOT NULL DEFAULT 'not_submitted',

    reviewed_by UUID,
    reviewed_at TIMESTAMPTZ,

    -- Teacher or backend process responsible for marking
    marked_by UUID,
    marked_at TIMESTAMPTZ
);


-- =====================================================
-- 8. LEAVE REQUESTS
-- =====================================================

CREATE TABLE public.leave_requests (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    student_id UUID NOT NULL,
    enrollment_id UUID NOT NULL,

    leave_date DATE NOT NULL,

    -- Allowed reasons will be restricted in Migration 003
    reason TEXT NOT NULL,

    request_status TEXT NOT NULL DEFAULT 'pending',

    reviewed_by UUID,
    reviewed_at TIMESTAMPTZ,

    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);


-- =====================================================
-- 9. ATTENDANCE CORRECTION HISTORY
-- =====================================================

CREATE TABLE public.attendance_corrections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    attendance_id UUID NOT NULL,

    old_status TEXT NOT NULL,
    new_status TEXT NOT NULL,

    corrected_by UUID NOT NULL,
    corrected_at TIMESTAMPTZ NOT NULL DEFAULT now()
);


-- =====================================================
-- 10. STUDENT REFERENCE PHOTO HISTORY
-- =====================================================

CREATE TABLE public.student_reference_photos (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    student_id UUID NOT NULL,

    photo_path TEXT NOT NULL,
    academic_year TEXT NOT NULL,

    uploaded_by UUID NOT NULL,
    uploaded_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    -- Only one current reference photo per student
    is_current BOOLEAN NOT NULL DEFAULT true
);


-- =====================================================
-- 11. STUDENT ACTIVATION AND PASSWORD RESET OTPs
-- =====================================================

CREATE TABLE public.student_auth_otps (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    student_id UUID NOT NULL,

    -- activation / password_reset
    otp_type TEXT NOT NULL,

    -- Store only a secure hash, never the plain OTP
    otp_hash TEXT NOT NULL,

    expires_at TIMESTAMPTZ NOT NULL,
    used_at TIMESTAMPTZ,

    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);


-- =====================================================
-- END OF MASS MIGRATION 002
-- =====================================================

/*
====================================================
FILE SUMMARY: Migration 002 — Core Tables

Includes:
1. Preserves the legacy students table.
2. Creates classes and students tables.
3. Creates enrollments and student ID counters.
4. Creates attendance sessions and attendance records.
5. Creates leave requests.
6. Creates attendance corrections.
7. Creates student reference photos.
8. Creates student authentication OTP records.
9. Keeps attendance marked_at nullable.

Purpose:
Creates the core database structure required
for MASS student management and attendance.
====================================================
*/