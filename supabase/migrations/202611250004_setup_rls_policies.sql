
-- =====================================================
-- MASS MIGRATION 004
-- Security, RLS, Permissions and Workflow Functions
-- Prototype Version
-- Roles: teacher / student
-- =====================================================


-- =====================================================
-- 1. HELPER FUNCTIONS
-- =====================================================

CREATE OR REPLACE FUNCTION public.is_teacher()
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.profiles p
        WHERE p.id = (SELECT auth.uid())
          AND p.role = 'teacher'
    );
$$;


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
    );
$$;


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
          AND e.is_current = TRUE
          AND s.user_id = (SELECT auth.uid())
          AND s.is_active = TRUE
    );
$$;


-- Teacher has broad V1 access.
CREATE OR REPLACE FUNCTION public.is_teacher_of_class(
    _class_id UUID
)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT public.is_teacher()
       AND EXISTS (
            SELECT 1
            FROM public.classes c
            WHERE c.id = _class_id
       );
$$;


CREATE OR REPLACE FUNCTION public.is_teacher_of_enrollment(
    _enrollment_id UUID
)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT public.is_teacher()
       AND EXISTS (
            SELECT 1
            FROM public.enrollments e
            WHERE e.id = _enrollment_id
       );
$$;


CREATE OR REPLACE FUNCTION public.is_teacher_of_attendance(
    _attendance_id UUID
)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT public.is_teacher()
       AND EXISTS (
            SELECT 1
            FROM public.attendance a
            WHERE a.id = _attendance_id
       );
$$;


-- Validate student attendance submission.
CREATE OR REPLACE FUNCTION public.can_submit_attendance(
    _student_id UUID,
    _enrollment_id UUID,
    _session_id UUID,
    _attendance_date DATE
)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT
        public.is_student_owner(_student_id)
        AND EXISTS (
            SELECT 1
            FROM public.students st
            JOIN public.enrollments e
              ON e.student_id = st.id
            JOIN public.attendance_sessions s
              ON s.class_id = e.class_id
            WHERE st.id = _student_id
              AND st.is_active = TRUE
              AND e.id = _enrollment_id
              AND e.is_current = TRUE
              AND s.id = _session_id
              AND s.attendance_date = _attendance_date
              AND s.session_status IN ('open', 'first_submitted')
              AND now() <= s.deadline_at
        );
$$;


-- Validate student leave request.
CREATE OR REPLACE FUNCTION public.can_submit_leave_request(
    _student_id UUID,
    _enrollment_id UUID
)
RETURNS BOOLEAN
LANGUAGE SQL
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT
        public.is_student_owner(_student_id)
        AND EXISTS (
            SELECT 1
            FROM public.students st
            JOIN public.enrollments e
              ON e.student_id = st.id
            WHERE st.id = _student_id
              AND st.is_active = TRUE
              AND e.id = _enrollment_id
              AND e.is_current = TRUE
        );
$$;


-- =====================================================
-- 2. HELPER FUNCTION PERMISSIONS
-- =====================================================

REVOKE ALL ON FUNCTION public.is_teacher()
FROM PUBLIC;

REVOKE ALL ON FUNCTION public.is_student_owner(UUID)
FROM PUBLIC;

REVOKE ALL ON FUNCTION public.is_student_in_class(UUID)
FROM PUBLIC;

REVOKE ALL ON FUNCTION public.is_teacher_of_class(UUID)
FROM PUBLIC;

REVOKE ALL ON FUNCTION public.is_teacher_of_enrollment(UUID)
FROM PUBLIC;

REVOKE ALL ON FUNCTION public.is_teacher_of_attendance(UUID)
FROM PUBLIC;

REVOKE ALL ON FUNCTION public.can_submit_attendance(UUID, UUID, UUID, DATE)
FROM PUBLIC;

REVOKE ALL ON FUNCTION public.can_submit_leave_request(UUID, UUID)
FROM PUBLIC;


GRANT EXECUTE ON FUNCTION public.is_teacher()
TO authenticated;

GRANT EXECUTE ON FUNCTION public.is_student_owner(UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.is_student_in_class(UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.is_teacher_of_class(UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.is_teacher_of_enrollment(UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.is_teacher_of_attendance(UUID)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.can_submit_attendance(UUID, UUID, UUID, DATE)
TO authenticated;

GRANT EXECUTE ON FUNCTION public.can_submit_leave_request(UUID, UUID)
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
-- 4. ENABLE RLS ON MASS TABLES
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
-- 5. REMOVE DEFAULT TABLE PERMISSIONS
-- =====================================================

REVOKE ALL ON TABLE public.profiles FROM anon, authenticated;
REVOKE ALL ON TABLE public.classes FROM anon, authenticated;
REVOKE ALL ON TABLE public.students FROM anon, authenticated;
REVOKE ALL ON TABLE public.enrollments FROM anon, authenticated;
REVOKE ALL ON TABLE public.student_id_counters FROM anon, authenticated;
REVOKE ALL ON TABLE public.attendance_sessions FROM anon, authenticated;
REVOKE ALL ON TABLE public.attendance FROM anon, authenticated;
REVOKE ALL ON TABLE public.leave_requests FROM anon, authenticated;
REVOKE ALL ON TABLE public.attendance_corrections FROM anon, authenticated;
REVOKE ALL ON TABLE public.student_reference_photos FROM anon, authenticated;
REVOKE ALL ON TABLE public.student_auth_otps FROM anon, authenticated;


-- =====================================================
-- 6. PROFILES POLICIES
-- =====================================================

CREATE POLICY "Users can view own profile"
ON public.profiles
FOR SELECT
TO authenticated
USING (
    id = (SELECT auth.uid())
);

CREATE POLICY "Teachers can view all profiles"
ON public.profiles
FOR SELECT
TO authenticated
USING (
    public.is_teacher()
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
-- 7. CLASSES POLICIES
-- =====================================================

CREATE POLICY "Teachers can view all classes"
ON public.classes
FOR SELECT
TO authenticated
USING (
    public.is_teacher()
);

CREATE POLICY "Students can view enrolled classes"
ON public.classes
FOR SELECT
TO authenticated
USING (
    public.is_student_in_class(id)
);

CREATE POLICY "Teachers can create classes"
ON public.classes
FOR INSERT
TO authenticated
WITH CHECK (
    public.is_teacher()
    AND teacher_id = (SELECT auth.uid())
);

CREATE POLICY "Teachers can update classes"
ON public.classes
FOR UPDATE
TO authenticated
USING (
    public.is_teacher()
)
WITH CHECK (
    public.is_teacher()
);


-- =====================================================
-- 8. STUDENTS POLICIES
-- =====================================================

CREATE POLICY "Teachers can view all students"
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

CREATE POLICY "Teachers can create students"
ON public.students
FOR INSERT
TO authenticated
WITH CHECK (
    public.is_teacher()
);

CREATE POLICY "Teachers can update students"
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
-- 9. ENROLLMENTS POLICIES
-- =====================================================

CREATE POLICY "Teachers can view all enrollments"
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

CREATE POLICY "Teachers can create enrollments"
ON public.enrollments
FOR INSERT
TO authenticated
WITH CHECK (
    public.is_teacher()
);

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
-- 10. STUDENT ID COUNTERS POLICIES
-- =====================================================

CREATE POLICY "Teachers can view ID counters"
ON public.student_id_counters
FOR SELECT
TO authenticated
USING (
    public.is_teacher()
);


-- No direct INSERT, UPDATE or DELETE policies.
-- Sequence allocation will be handled by trusted functions.


-- =====================================================
-- 11. ATTENDANCE SESSIONS POLICIES
-- =====================================================

CREATE POLICY "Teachers can view all attendance sessions"
ON public.attendance_sessions
FOR SELECT
TO authenticated
USING (
    public.is_teacher()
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
    public.is_teacher()
    AND started_by = (SELECT auth.uid())
);



-- =====================================================
-- 12. ATTENDANCE POLICIES
-- =====================================================

CREATE POLICY "Teachers can view all attendance"
ON public.attendance
FOR SELECT
TO authenticated
USING (
    public.is_teacher()
);

CREATE POLICY "Students can view own attendance"
ON public.attendance
FOR SELECT
TO authenticated
USING (
    public.is_student_owner(student_id)
);


CREATE POLICY "Students can submit own attendance once"
ON public.attendance
FOR INSERT
TO authenticated
WITH CHECK (
    marked_by IS NULL
    AND status IS NULL
    AND review_status = 'submitted'
    AND selfie_path IS NOT NULL
    AND BTRIM(selfie_path) <> ''
    AND submitted_at IS NOT NULL
    AND reviewed_by IS NULL
    AND reviewed_at IS NULL
    AND marked_at IS NULL
    AND public.can_submit_attendance(
        student_id,
        enrollment_id,
        session_id,
        attendance_date
    )
);


CREATE POLICY "Teachers can create attendance records"
ON public.attendance
FOR INSERT
TO authenticated
WITH CHECK (
    public.is_teacher()
    AND marked_by = (SELECT auth.uid())
);


-- No direct UPDATE policy.
-- Attendance changes happen through controlled functions.


-- =====================================================
-- 13. LEAVE REQUESTS POLICIES
-- =====================================================

CREATE POLICY "Students can view own leave requests"
ON public.leave_requests
FOR SELECT
TO authenticated
USING (
    public.is_student_owner(student_id)
);

CREATE POLICY "Teachers can view all leave requests"
ON public.leave_requests
FOR SELECT
TO authenticated
USING (
    public.is_teacher()
);

CREATE POLICY "Students can submit own leave requests"
ON public.leave_requests
FOR INSERT
TO authenticated
WITH CHECK (
    request_status = 'pending'
    AND reviewed_by IS NULL
    AND reviewed_at IS NULL
    AND public.can_submit_leave_request(
        student_id,
        enrollment_id
    )
);


-- No direct UPDATE policy.
-- Leave decisions happen through review_leave_request().


-- =====================================================
-- 14. ATTENDANCE CORRECTION POLICIES
-- =====================================================

CREATE POLICY "Teachers can view all corrections"
ON public.attendance_corrections
FOR SELECT
TO authenticated
USING (
    public.is_teacher()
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


-- No direct INSERT, UPDATE or DELETE policy.
-- Corrections are created through correct_attendance().


-- =====================================================
-- 15. REFERENCE PHOTO HISTORY POLICIES
-- =====================================================

CREATE POLICY "Teachers can view all reference photos"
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
-- 16. STUDENT AUTH OTP POLICIES
-- =====================================================

CREATE POLICY "Teachers can view student OTP metadata"
ON public.student_auth_otps
FOR SELECT
TO authenticated
USING (
    public.is_teacher()
);

CREATE POLICY "Teachers can create student OTP records"
ON public.student_auth_otps
FOR INSERT
TO authenticated
WITH CHECK (
    public.is_teacher()
    AND created_by = (SELECT auth.uid())
);


-- No direct UPDATE policy.
-- OTP verification and consumption will use trusted functions.


-- =====================================================
-- 17. CONTROLLED ATTENDANCE REVIEW FUNCTION
-- =====================================================

CREATE OR REPLACE FUNCTION public.review_attendance_submission(
    _attendance_id UUID,
    _decision TEXT
)
RETURNS VOID
LANGUAGE PLPGSQL
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_review_status TEXT;
BEGIN
    IF NOT public.is_teacher() THEN
        RAISE EXCEPTION 'Only teachers can review attendance';
    END IF;

    IF _decision IS NULL
       OR _decision NOT IN ('approved', 'rejected') THEN
        RAISE EXCEPTION 'Invalid attendance decision';
    END IF;

    SELECT a.review_status
    INTO v_review_status
    FROM public.attendance a
    WHERE a.id = _attendance_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Attendance record not found';
    END IF;

    IF v_review_status <> 'submitted' THEN
        RAISE EXCEPTION 'Attendance is not awaiting review';
    END IF;

    UPDATE public.attendance
    SET
        review_status = _decision,
        status = CASE
            WHEN _decision = 'approved' THEN 'present'
            ELSE 'absent'
        END,
        reviewed_by = (SELECT auth.uid()),
        reviewed_at = now(),
        marked_by = (SELECT auth.uid()),
        marked_at = now()
    WHERE id = _attendance_id;
END;
$$;


-- =====================================================
-- 18. CONTROLLED LEAVE REVIEW FUNCTION
-- =====================================================

CREATE OR REPLACE FUNCTION public.review_leave_request(
    _request_id UUID,
    _decision TEXT
)
RETURNS VOID
LANGUAGE PLPGSQL
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_request RECORD;
    v_attendance_id UUID;
    v_attendance_status TEXT;
BEGIN
    IF NOT public.is_teacher() THEN
        RAISE EXCEPTION 'Only teachers can review leave requests';
    END IF;

    IF _decision IS NULL
       OR _decision NOT IN ('approved', 'rejected') THEN
        RAISE EXCEPTION 'Invalid leave decision';
    END IF;

    SELECT
        lr.id,
        lr.student_id,
        lr.enrollment_id,
        lr.leave_date,
        lr.request_status
    INTO v_request
    FROM public.leave_requests lr
    WHERE lr.id = _request_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Leave request not found';
    END IF;

    IF v_request.request_status <> 'pending' THEN
        RAISE EXCEPTION 'Leave request has already been reviewed';
    END IF;

    -- Never overwrite an existing attendance record.
    SELECT a.id
    INTO v_attendance_id
    FROM public.attendance a
    WHERE a.enrollment_id = v_request.enrollment_id
      AND a.attendance_date = v_request.leave_date
    FOR UPDATE;

    IF FOUND THEN
        RAISE EXCEPTION
            'Attendance already exists for this date. Leave request cannot be applied automatically.';
    END IF;

    v_attendance_status := CASE
        WHEN _decision = 'approved' THEN 'leave'
        ELSE 'absent'
    END;

    UPDATE public.leave_requests
    SET
        request_status = _decision,
        reviewed_by = (SELECT auth.uid()),
        reviewed_at = now()
    WHERE id = _request_id;

    INSERT INTO public.attendance (
        student_id,
        enrollment_id,
        attendance_date,
        status,
        review_status,
        marked_by,
        marked_at
    )
    VALUES (
        v_request.student_id,
        v_request.enrollment_id,
        v_request.leave_date,
        v_attendance_status,
        'not_submitted',
        (SELECT auth.uid()),
        now()
    );
END;
$$;


-- =====================================================
-- 19. CONTROLLED ATTENDANCE CORRECTION FUNCTION
-- =====================================================

CREATE OR REPLACE FUNCTION public.correct_attendance(
    _attendance_id UUID,
    _new_status TEXT
)
RETURNS VOID
LANGUAGE PLPGSQL
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    v_old_status TEXT;
    v_session_status TEXT;
    v_attendance_date DATE;
    v_is_leave_record BOOLEAN;
BEGIN
    IF NOT public.is_teacher() THEN
        RAISE EXCEPTION 'Only teachers can correct attendance';
    END IF;

    IF _new_status IS NULL
       OR _new_status NOT IN ('present', 'absent', 'leave') THEN
        RAISE EXCEPTION 'Invalid attendance status';
    END IF;

    SELECT
        a.status,
        s.session_status,
        a.attendance_date,
        (
            a.session_id IS NULL
            AND EXISTS (
                SELECT 1
                FROM public.leave_requests lr
                WHERE lr.enrollment_id = a.enrollment_id
                  AND lr.leave_date = a.attendance_date
                  AND lr.request_status IN ('approved', 'rejected')
            )
        )
    INTO
        v_old_status,
        v_session_status,
        v_attendance_date,
        v_is_leave_record
    FROM public.attendance a
    LEFT JOIN public.attendance_sessions s
      ON s.id = a.session_id
    WHERE a.id = _attendance_id
    FOR UPDATE OF a;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Attendance record not found';
    END IF;

    IF v_old_status IS NULL THEN
        RAISE EXCEPTION 'Attendance has not been finalized';
    END IF;

    -- Normal attendance requires a finalized session.
    -- Leave-generated attendance has no session, so it is
    -- eligible for correction after its attendance date.
    IF v_session_status IS DISTINCT FROM 'finalized'
       AND NOT (
           v_is_leave_record
           AND v_attendance_date < CURRENT_DATE
       ) THEN
        RAISE EXCEPTION 'Attendance must be finalized before correction';
    END IF;

    IF v_old_status = _new_status THEN
        RAISE EXCEPTION 'New status is the same as old status';
    END IF;

    INSERT INTO public.attendance_corrections (
        attendance_id,
        old_status,
        new_status,
        corrected_by
    )
    VALUES (
        _attendance_id,
        v_old_status,
        _new_status,
        (SELECT auth.uid())
    );

    UPDATE public.attendance
    SET
        status = _new_status,
        marked_by = (SELECT auth.uid()),
        marked_at = now()
    WHERE id = _attendance_id;
END;
$$;


-- =====================================================
-- 20. WORKFLOW FUNCTION PERMISSIONS
-- =====================================================

REVOKE ALL ON FUNCTION
    public.review_attendance_submission(UUID, TEXT)
FROM PUBLIC, anon;

REVOKE ALL ON FUNCTION
    public.review_leave_request(UUID, TEXT)
FROM PUBLIC, anon;

REVOKE ALL ON FUNCTION
    public.correct_attendance(UUID, TEXT)
FROM PUBLIC, anon;


GRANT EXECUTE ON FUNCTION
    public.review_attendance_submission(UUID, TEXT)
TO authenticated;

GRANT EXECUTE ON FUNCTION
    public.review_leave_request(UUID, TEXT)
TO authenticated;

GRANT EXECUTE ON FUNCTION
    public.correct_attendance(UUID, TEXT)
TO authenticated;


-- =====================================================
-- 21. TABLE PERMISSIONS
-- =====================================================

GRANT SELECT, UPDATE (full_name)
ON public.profiles
TO authenticated;

GRANT SELECT, INSERT, UPDATE
ON public.classes
TO authenticated;

GRANT SELECT, INSERT, UPDATE
ON public.students
TO authenticated;

GRANT SELECT, INSERT, UPDATE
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

GRANT SELECT, INSERT
ON public.leave_requests
TO authenticated;

GRANT SELECT
ON public.attendance_corrections
TO authenticated;

GRANT SELECT, INSERT
ON public.student_reference_photos
TO authenticated;

GRANT UPDATE (is_current)
ON public.student_reference_photos
TO authenticated;


-- OTP: allow metadata reading, but never expose otp_hash.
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

GRANT INSERT
ON public.student_auth_otps
TO authenticated;


-- =====================================================
-- 22. AUTH SIGNUP TRIGGER FUNCTION
-- New users receive student role by default.
-- Teacher role must be assigned through trusted access.
-- =====================================================

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE PLPGSQL
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    IF NEW.email IS NULL OR BTRIM(NEW.email) = '' THEN
        RAISE EXCEPTION
            'MASS accounts require an email address';
    END IF;

    INSERT INTO public.profiles (
        id,
        full_name,
        email,
        role
    )
    VALUES (
        NEW.id,
        COALESCE(
            NULLIF(
                BTRIM(NEW.raw_user_meta_data ->> 'full_name'),
                ''
            ),
            'New User'
        ),
        LOWER(BTRIM(NEW.email)),
        'student'
    )
    ON CONFLICT (id) DO NOTHING;

    RETURN NEW;
END;
$$;


REVOKE ALL ON FUNCTION public.handle_new_user()
FROM PUBLIC, anon, authenticated;


-- =====================================================
-- 23. AUTH SIGNUP TRIGGER
-- =====================================================

DROP TRIGGER IF EXISTS on_auth_user_created
ON auth.users;

CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE FUNCTION public.handle_new_user();


-- =====================================================
-- END OF MASS MIGRATION 004
-- =====================================================

/*
-- ====================================================
-- FILE SUMMARY: Migration 004 — Security & Workflow

-- Includes:
-- 1. Creates security helper functions.
-- 2. Enables Row Level Security (RLS).
-- 3. Defines teacher and student access policies.
-- 4. Restricts sensitive table permissions.
-- 5. Protects student OTP hashes.
-- 6. Controls attendance submission and review.
-- 7. Controls leave request approval and rejection.
-- 8. Supports attendance correction with history.
-- 9. Creates the Supabase Auth profile trigger.
-- 10. Enforces teacher and student role permissions.
-- 11. Prevents direct teacher UPDATE of attendance sessions.
-- 
-- Purpose:
-- Secures MASS database access and controls
-- student, teacher, attendance and leave workflows.
-- -- ====================================================
*/