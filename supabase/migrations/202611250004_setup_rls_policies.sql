-- MASS Migration 004
-- Row Level Security, Permissions, Helper Functions and Auth Trigger

-- =====================================================
-- 1. HELPER FUNCTIONS
-- =====================================================

-- Check whether the logged-in user is an active teacher
-- linked in the primary teachers table.
CREATE OR REPLACE FUNCTION public.is_teacher()
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.teachers t
        WHERE t.user_id = (SELECT auth.uid())
          AND t.is_active = TRUE
          AND t.role = 'teacher'
    );
$$;


-- Check whether the logged-in user owns a student record.
CREATE OR REPLACE FUNCTION public.is_student_owner(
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
        FROM public.students s
        WHERE s.id = _student_id
          AND s.user_id = (SELECT auth.uid())
          AND s.is_active = TRUE
    );
$$;


-- Check whether the logged-in teacher is assigned as
-- Class Teacher to a class.
CREATE OR REPLACE FUNCTION public.is_teacher_of_class(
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
        FROM public.classes c
        JOIN public.teachers t
          ON t.id = c.teacher_id
        WHERE c.id = _class_id
          AND t.user_id = (SELECT auth.uid())
          AND t.is_active = TRUE
          AND public.is_teacher()
    );
$$;


-- Check whether a student is enrolled in a class.
CREATE OR REPLACE FUNCTION public.is_student_in_class(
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
        FROM public.enrollments e
        JOIN public.students s
          ON s.id = e.student_id
        WHERE e.class_id = _class_id
          AND s.user_id = (SELECT auth.uid())
          AND s.is_active = TRUE
    );
$$;


-- Check whether a teacher is assigned to the class
-- associated with an enrollment.
CREATE OR REPLACE FUNCTION public.is_teacher_of_enrollment(
    _enrollment_id UUID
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
        JOIN public.teachers t
          ON t.id = c.teacher_id
        WHERE e.id = _enrollment_id
          AND t.user_id = (SELECT auth.uid())
          AND t.is_active = TRUE
          AND public.is_teacher()
    );
$$;


-- Check whether a teacher is assigned to the class
-- associated with an attendance record.
CREATE OR REPLACE FUNCTION public.is_teacher_of_attendance(
    _attendance_id UUID
)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.attendance a
        JOIN public.enrollments e
          ON e.id = a.enrollment_id
        JOIN public.classes c
          ON c.id = e.class_id
        JOIN public.teachers t
          ON t.id = c.teacher_id
        WHERE a.id = _attendance_id
          AND t.user_id = (SELECT auth.uid())
          AND t.is_active = TRUE
          AND public.is_teacher()
    );
$$;


-- =====================================================
-- 2. FUNCTION PERMISSIONS
-- =====================================================

REVOKE ALL ON FUNCTION public.is_teacher()
FROM PUBLIC;

REVOKE ALL ON FUNCTION public.is_student_owner(UUID)
FROM PUBLIC;

REVOKE ALL ON FUNCTION public.is_teacher_of_class(UUID)
FROM PUBLIC;

REVOKE ALL ON FUNCTION public.is_student_in_class(UUID)
FROM PUBLIC;

REVOKE ALL ON FUNCTION public.is_teacher_of_enrollment(UUID)
FROM PUBLIC;

REVOKE ALL ON FUNCTION public.is_teacher_of_attendance(UUID)
FROM PUBLIC;


GRANT EXECUTE ON FUNCTION public.is_teacher()
TO authenticated;

GRANT EXECUTE ON FUNCTION public.is_student_owner(UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.is_teacher_of_class(UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.is_student_in_class(UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.is_teacher_of_enrollment(UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.is_teacher_of_attendance(UUID)
TO authenticated;


-- =====================================================
-- 3. LEGACY TABLE SECURITY
-- =====================================================

ALTER TABLE public.students_legacy
ENABLE ROW LEVEL SECURITY;

REVOKE ALL PRIVILEGES
ON TABLE public.students_legacy
FROM anon, authenticated;


-- =====================================================
-- 4. ENABLE RLS ON ALL MASS TABLES
-- =====================================================

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.classes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.students ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.enrollments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.student_id_counters ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leave_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.attendance_corrections ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.student_reference_photos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.student_auth_otps ENABLE ROW LEVEL SECURITY;


-- =====================================================
-- 5. PROFILES POLICIES
-- =====================================================

CREATE POLICY "Users can view own profile"
ON public.profiles
FOR SELECT
TO authenticated
USING (
    id = (SELECT auth.uid())
);


CREATE POLICY "Users can update own profile name"
ON public.profiles
FOR UPDATE
TO authenticated
USING (
    id = (SELECT auth.uid())
)
WITH CHECK (
    id = (SELECT auth.uid())
);


-- =====================================================
-- 6. CLASSES POLICIES
-- =====================================================

CREATE POLICY "Teachers can view assigned classes"
ON public.classes
FOR SELECT
TO authenticated
USING (
    public.is_teacher_of_class(id)
);


CREATE POLICY "Students can view enrolled classes"
ON public.classes
FOR SELECT
TO authenticated
USING (
    public.is_student_in_class(id)
);


CREATE POLICY "Teachers can create assigned classes"
ON public.classes
FOR INSERT
TO authenticated
WITH CHECK (
    public.is_teacher()
    AND EXISTS (
        SELECT 1
        FROM public.teachers t
        WHERE t.id = teacher_id
          AND t.user_id = (SELECT auth.uid())
          AND t.is_active = TRUE
    )
);


CREATE POLICY "Teachers can update assigned classes"
ON public.classes
FOR UPDATE
TO authenticated
USING (
    public.is_teacher_of_class(id)
)
WITH CHECK (
    public.is_teacher()
    AND EXISTS (
        SELECT 1
        FROM public.teachers t
        WHERE t.id = teacher_id
          AND t.user_id = (SELECT auth.uid())
          AND t.is_active = TRUE
    )
);


-- =====================================================
-- 7. STUDENTS POLICIES
-- =====================================================

CREATE POLICY "Teachers can view student records"
ON public.students
FOR SELECT
TO authenticated
USING (
    public.is_teacher()
);


CREATE POLICY "Students can view own record"
ON public.students
FOR SELECT
TO authenticated
USING (
    user_id = (SELECT auth.uid())
);


-- Student INSERT is restricted.
-- New student records must use admit_student() or CSV/admin import.

CREATE POLICY "Teachers can update student records"
ON public.students
FOR UPDATE
TO authenticated
USING (
    public.is_teacher()
)
WITH CHECK (
    public.is_teacher()
);


-- =====================================================
-- 8. ENROLLMENTS POLICIES
-- =====================================================

CREATE POLICY "Teachers can view enrollments"
ON public.enrollments
FOR SELECT
TO authenticated
USING (
    public.is_teacher()
);


CREATE POLICY "Students can view own enrollments"
ON public.enrollments
FOR SELECT
TO authenticated
USING (
    public.is_student_owner(student_id)
);


-- Enrollment INSERT is restricted.
-- New enrollments must use admit_student() or CSV/admin import.

CREATE POLICY "Teachers can update enrollments"
ON public.enrollments
FOR UPDATE
TO authenticated
USING (
    public.is_teacher()
)
WITH CHECK (
    public.is_teacher()
);


-- =====================================================
-- 9. STUDENT ID COUNTERS POLICIES
-- =====================================================

CREATE POLICY "Teachers can view ID counters"
ON public.student_id_counters
FOR SELECT
TO authenticated
USING (
    public.is_teacher()
);


-- =====================================================
-- 10. ATTENDANCE SESSIONS POLICIES
-- =====================================================

CREATE POLICY "Teachers can view assigned sessions"
ON public.attendance_sessions
FOR SELECT
TO authenticated
USING (
    public.is_teacher_of_class(class_id)
);


CREATE POLICY "Students can view own class sessions"
ON public.attendance_sessions
FOR SELECT
TO authenticated
USING (
    public.is_student_in_class(class_id)
);


CREATE POLICY "Teachers can create attendance sessions"
ON public.attendance_sessions
FOR INSERT
TO authenticated
WITH CHECK (
    public.is_teacher_of_class(class_id)
    AND started_by = (SELECT auth.uid())
);


CREATE POLICY "Teachers can update assigned sessions"
ON public.attendance_sessions
FOR UPDATE
TO authenticated
USING (
    public.is_teacher_of_class(class_id)
)
WITH CHECK (
    public.is_teacher_of_class(class_id)
);


-- =====================================================
-- 11. ATTENDANCE POLICIES
-- =====================================================

CREATE POLICY "Teachers can view assigned attendance"
ON public.attendance
FOR SELECT
TO authenticated
USING (
    public.is_teacher_of_enrollment(enrollment_id)
);


CREATE POLICY "Students can view own attendance"
ON public.attendance
FOR SELECT
TO authenticated
USING (
    public.is_student_owner(student_id)
);


CREATE POLICY "Students can submit own attendance selfie"
ON public.attendance
FOR INSERT
TO authenticated
WITH CHECK (
    public.is_student_owner(student_id)
    AND marked_by = (SELECT auth.uid())
    AND status IS NULL
    AND review_status = 'submitted'
    AND selfie_path IS NOT NULL
    AND submitted_at IS NOT NULL
    AND EXISTS (
        SELECT 1
        FROM public.attendance_sessions s
        WHERE s.id = session_id
          AND s.session_status = 'open'
          AND s.class_id = (
              SELECT e.class_id
              FROM public.enrollments e
              WHERE e.id = enrollment_id
                AND e.student_id = student_id
          )
    )
);


CREATE POLICY "Teachers can create assigned attendance"
ON public.attendance
FOR INSERT
TO authenticated
WITH CHECK (
    public.is_teacher_of_enrollment(enrollment_id)
    AND marked_by = (SELECT auth.uid())
);


CREATE POLICY "Teachers can review assigned attendance"
ON public.attendance
FOR UPDATE
TO authenticated
USING (
    public.is_teacher_of_enrollment(enrollment_id)
)
WITH CHECK (
    public.is_teacher_of_enrollment(enrollment_id)
    AND reviewed_by = (SELECT auth.uid())
    AND reviewed_at IS NOT NULL
);


CREATE POLICY "Students can resubmit rejected attendance"
ON public.attendance
FOR UPDATE
TO authenticated
USING (
    public.is_student_owner(student_id)
    AND review_status = 'rejected'
)
WITH CHECK (
    public.is_student_owner(student_id)
    AND status IS NULL
    AND review_status = 'submitted'
    AND selfie_path IS NOT NULL
    AND submitted_at IS NOT NULL
);


-- =====================================================
-- 12. LEAVE REQUESTS POLICIES
-- =====================================================

CREATE POLICY "Students can view own leave requests"
ON public.leave_requests
FOR SELECT
TO authenticated
USING (
    public.is_student_owner(student_id)
);


CREATE POLICY "Teachers can view assigned leave requests"
ON public.leave_requests
FOR SELECT
TO authenticated
USING (
    public.is_teacher_of_enrollment(enrollment_id)
);


CREATE POLICY "Students can submit own leave requests"
ON public.leave_requests
FOR INSERT
TO authenticated
WITH CHECK (
    public.is_student_owner(student_id)
    AND request_status = 'pending'
    AND reviewed_by IS NULL
    AND reviewed_at IS NULL
);


CREATE POLICY "Teachers can review assigned leave requests"
ON public.leave_requests
FOR UPDATE
TO authenticated
USING (
    public.is_teacher_of_enrollment(enrollment_id)
    AND request_status = 'pending'
)
WITH CHECK (
    public.is_teacher_of_enrollment(enrollment_id)
    AND request_status IN ('approved', 'rejected')
    AND reviewed_by = (SELECT auth.uid())
    AND reviewed_at IS NOT NULL
);


-- =====================================================
-- 13. ATTENDANCE CORRECTIONS POLICIES
-- =====================================================

CREATE POLICY "Teachers can view assigned corrections"
ON public.attendance_corrections
FOR SELECT
TO authenticated
USING (
    public.is_teacher_of_attendance(attendance_id)
);


CREATE POLICY "Students can view own correction history"
ON public.attendance_corrections
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1
        FROM public.attendance a
        WHERE a.id = attendance_id
          AND public.is_student_owner(a.student_id)
    )
);


CREATE POLICY "Teachers can create assigned corrections"
ON public.attendance_corrections
FOR INSERT
TO authenticated
WITH CHECK (
    public.is_teacher_of_attendance(attendance_id)
    AND corrected_by = (SELECT auth.uid())
);


-- =====================================================
-- 14. REFERENCE PHOTO HISTORY POLICIES
-- =====================================================

CREATE POLICY "Teachers can view reference photo history"
ON public.student_reference_photos
FOR SELECT
TO authenticated
USING (
    public.is_teacher()
);


CREATE POLICY "Students can view own reference photos"
ON public.student_reference_photos
FOR SELECT
TO authenticated
USING (
    public.is_student_owner(student_id)
);


CREATE POLICY "Teachers can add reference photos"
ON public.student_reference_photos
FOR INSERT
TO authenticated
WITH CHECK (
    public.is_teacher()
    AND uploaded_by = (SELECT auth.uid())
);


CREATE POLICY "Teachers can update reference photo history"
ON public.student_reference_photos
FOR UPDATE
TO authenticated
USING (
    public.is_teacher()
)
WITH CHECK (
    public.is_teacher()
);


-- =====================================================
-- 15. STUDENT AUTH OTP POLICIES
-- =====================================================

CREATE POLICY "Teachers can view student OTP status"
ON public.student_auth_otps
FOR SELECT
TO authenticated
USING (
    public.is_teacher()
);


-- =====================================================
-- 16. TABLE PERMISSIONS
-- =====================================================

GRANT SELECT, UPDATE (full_name)
ON public.profiles
TO authenticated;


GRANT SELECT, INSERT, UPDATE
ON public.classes
TO authenticated;


GRANT SELECT, UPDATE
ON public.students
TO authenticated;


GRANT SELECT, UPDATE
ON public.enrollments
TO authenticated;


GRANT SELECT
ON public.student_id_counters
TO authenticated;


GRANT SELECT, INSERT, UPDATE
ON public.attendance_sessions
TO authenticated;


GRANT SELECT, INSERT
ON public.attendance
TO authenticated;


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


GRANT SELECT, INSERT
ON public.leave_requests
TO authenticated;


GRANT UPDATE (
    request_status,
    reviewed_by,
    reviewed_at
)
ON public.leave_requests
TO authenticated;


GRANT SELECT, INSERT
ON public.attendance_corrections
TO authenticated;


GRANT SELECT, INSERT, UPDATE
ON public.student_reference_photos
TO authenticated;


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
-- 17. AUTH SIGNUP TRIGGER FUNCTION
-- No default role is assigned automatically.
-- If an active teacher record matches this email and is
-- unlinked, link it and set role = 'teacher'; otherwise
-- leave role = NULL until explicitly assigned/linked.
-- =====================================================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE PLPGSQL
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_teacher_id UUID;
    v_teacher_name TEXT;
    v_role TEXT := NULL;
    v_full_name TEXT;
BEGIN
    v_full_name := COALESCE(
        NULLIF(
            BTRIM(NEW.raw_user_meta_data ->> 'full_name'),
            ''
        ),
        'New User'
    );

    -- Check if an unlinked active teacher record matches this email
    -- (and user is not already a student).
    IF NEW.email IS NOT NULL
       AND to_regclass('public.teachers') IS NOT NULL
       AND NOT EXISTS (
           SELECT 1
           FROM public.students s
           WHERE s.user_id = NEW.id
             AND s.is_active = TRUE
       )
    THEN
        SELECT t.id, t.teacher_name
        INTO v_teacher_id, v_teacher_name
        FROM public.teachers t
        WHERE LOWER(BTRIM(t.email)) = LOWER(BTRIM(NEW.email))
          AND t.is_active = TRUE
          AND t.user_id IS NULL
        LIMIT 1;

        IF v_teacher_id IS NOT NULL THEN
            UPDATE public.teachers
            SET user_id = NEW.id
            WHERE id = v_teacher_id;

            v_role := 'teacher';
            v_full_name := COALESCE(
                NULLIF(BTRIM(v_teacher_name), ''),
                v_full_name
            );
        END IF;
    END IF;

    INSERT INTO public.profiles (
        id,
        full_name,
        email,
        role
    )
    VALUES (
        NEW.id,
        v_full_name,
        NEW.email,
        v_role
    )
    ON CONFLICT (id) DO NOTHING;

    RETURN NEW;
END;
$$;


REVOKE ALL ON FUNCTION public.handle_new_user()
FROM PUBLIC;


-- =====================================================
-- 18. AUTH SIGNUP TRIGGER
-- =====================================================

DROP TRIGGER IF EXISTS on_auth_user_created
ON auth.users;

CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE FUNCTION public.handle_new_user();


-- END OF MASS MIGRATION 004