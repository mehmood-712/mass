
-- =====================================================
-- MASS MIGRATION 003
-- Constraints and Indexes
-- V1: Single Institution / Teacher and Student Roles
-- =====================================================


-- =====================================================
-- 1. CLASSES
-- =====================================================

ALTER TABLE public.classes
    ADD CONSTRAINT classes_teacher_id_fkey
    FOREIGN KEY (teacher_id)
    REFERENCES public.profiles(id)
    ON DELETE RESTRICT;

ALTER TABLE public.classes
    ADD CONSTRAINT classes_name_section_year_unique
    UNIQUE (class_name, section, academic_year);

ALTER TABLE public.classes
    ADD CONSTRAINT classes_id_academic_year_unique
    UNIQUE (id, academic_year);

ALTER TABLE public.classes
    ADD CONSTRAINT classes_text_fields_check
    CHECK (
        BTRIM(class_name) <> ''
        AND class_name = BTRIM(class_name)
        AND BTRIM(section) <> ''
        AND section = BTRIM(section)
        AND BTRIM(academic_year) <> ''
        AND academic_year = BTRIM(academic_year)
    );


-- =====================================================
-- 2. STUDENTS
-- =====================================================

ALTER TABLE public.students
    ADD CONSTRAINT students_user_id_unique
    UNIQUE (user_id);

ALTER TABLE public.students
    ADD CONSTRAINT students_user_id_fkey
    FOREIGN KEY (user_id)
    REFERENCES public.profiles(id)
    ON DELETE SET NULL;

ALTER TABLE public.students
    ADD CONSTRAINT students_admission_identity_unique
    UNIQUE (
        school_code,
        initial_admission_class,
        initial_enrollment_year,
        student_sequence_number
    );

ALTER TABLE public.students
    ADD CONSTRAINT students_school_code_check
    CHECK (school_code = '01');

ALTER TABLE public.students
    ADD CONSTRAINT students_initial_class_format_check
    CHECK (initial_admission_class ~ '^[0-9]{2}$');

ALTER TABLE public.students
    ADD CONSTRAINT students_initial_year_check
    CHECK (initial_enrollment_year BETWEEN 1900 AND 9999);

ALTER TABLE public.students
    ADD CONSTRAINT students_sequence_number_check
    CHECK (student_sequence_number > 0);

ALTER TABLE public.students
    ADD CONSTRAINT students_permanent_id_check
    CHECK (
        permanent_student_id =
        'MASS-' ||
        school_code || '-' ||
        initial_admission_class || '-' ||
        initial_enrollment_year::TEXT || '-' ||
        LPAD(
            student_sequence_number::TEXT,
            GREATEST(3, LENGTH(student_sequence_number::TEXT)),
            '0'
        )
    );

ALTER TABLE public.students
    ADD CONSTRAINT students_gender_check
    CHECK (gender IN ('male', 'female', 'other'));

ALTER TABLE public.students
    ADD CONSTRAINT students_text_fields_check
    CHECK (
        BTRIM(full_name) <> ''
        AND full_name = BTRIM(full_name)
        AND BTRIM(father_name) <> ''
        AND father_name = BTRIM(father_name)
        AND BTRIM(parent_contact_number) <> ''
        AND parent_contact_number = BTRIM(parent_contact_number)
        AND BTRIM(home_address) <> ''
        AND home_address = BTRIM(home_address)
    );

ALTER TABLE public.students
    ADD CONSTRAINT students_admission_date_check
    CHECK (date_of_birth <= admission_date);


-- =====================================================
-- 3. ENROLLMENTS
-- =====================================================

ALTER TABLE public.enrollments
    ADD CONSTRAINT enrollments_student_id_fkey
    FOREIGN KEY (student_id)
    REFERENCES public.students(id)
    ON DELETE RESTRICT;

ALTER TABLE public.enrollments
    ADD CONSTRAINT enrollments_class_year_fkey
    FOREIGN KEY (class_id, academic_year)
    REFERENCES public.classes(id, academic_year)
    ON DELETE RESTRICT;

ALTER TABLE public.enrollments
    ADD CONSTRAINT enrollments_roll_number_class_unique
    UNIQUE (roll_number, class_id);

ALTER TABLE public.enrollments
    ADD CONSTRAINT enrollments_id_student_unique
    UNIQUE (id, student_id);

ALTER TABLE public.enrollments
    ADD CONSTRAINT enrollments_text_fields_check
    CHECK (
        BTRIM(academic_year) <> ''
        AND academic_year = BTRIM(academic_year)
        AND BTRIM(roll_number) <> ''
        AND roll_number = BTRIM(roll_number)
    );

CREATE UNIQUE INDEX enrollments_one_current_per_student
ON public.enrollments (student_id)
WHERE is_current = TRUE;


-- =====================================================
-- 4. STUDENT ID COUNTERS
-- =====================================================

ALTER TABLE public.student_id_counters
    ADD CONSTRAINT student_id_counters_class_year_unique
    UNIQUE (admission_class, enrollment_year);

ALTER TABLE public.student_id_counters
    ADD CONSTRAINT student_id_counters_class_format_check
    CHECK (admission_class ~ '^[0-9]{2}$');

ALTER TABLE public.student_id_counters
    ADD CONSTRAINT student_id_counters_year_check
    CHECK (enrollment_year BETWEEN 1900 AND 9999);

ALTER TABLE public.student_id_counters
    ADD CONSTRAINT student_id_counters_sequence_check
    CHECK (last_sequence_number >= 0);


-- =====================================================
-- 5. ATTENDANCE SESSIONS
-- =====================================================

ALTER TABLE public.attendance_sessions
    ADD CONSTRAINT attendance_sessions_class_year_fkey
    FOREIGN KEY (class_id, academic_year)
    REFERENCES public.classes(id, academic_year)
    ON DELETE RESTRICT;

ALTER TABLE public.attendance_sessions
    ADD CONSTRAINT attendance_sessions_started_by_fkey
    FOREIGN KEY (started_by)
    REFERENCES public.profiles(id)
    ON DELETE RESTRICT;

ALTER TABLE public.attendance_sessions
    ADD CONSTRAINT attendance_sessions_class_date_unique
    UNIQUE (class_id, attendance_date);

ALTER TABLE public.attendance_sessions
    ADD CONSTRAINT attendance_sessions_status_check
    CHECK (
        session_status IN ('open', 'first_submitted', 'finalized')
    );

ALTER TABLE public.attendance_sessions
    ADD CONSTRAINT attendance_sessions_deadline_check
    CHECK (deadline_at > started_at);

ALTER TABLE public.attendance_sessions
    ADD CONSTRAINT attendance_sessions_first_submission_check
    CHECK (
        first_submission_at IS NULL
        OR (
            first_submission_at >= started_at
            AND first_submission_at <= deadline_at
        )
    );

ALTER TABLE public.attendance_sessions
    ADD CONSTRAINT attendance_sessions_finalized_at_check
    CHECK (
        (session_status = 'finalized' AND finalized_at IS NOT NULL)
        OR
        (session_status <> 'finalized' AND finalized_at IS NULL)
    );

ALTER TABLE public.attendance_sessions
    ADD CONSTRAINT attendance_sessions_first_submitted_check
    CHECK (
        session_status <> 'first_submitted'
        OR first_submission_at IS NOT NULL
    );


-- =====================================================
-- 6. ATTENDANCE
-- =====================================================

ALTER TABLE public.attendance
    ADD CONSTRAINT attendance_enrollment_student_fkey
    FOREIGN KEY (enrollment_id, student_id)
    REFERENCES public.enrollments(id, student_id)
    ON DELETE RESTRICT;

ALTER TABLE public.attendance
    ADD CONSTRAINT attendance_session_id_fkey
    FOREIGN KEY (session_id)
    REFERENCES public.attendance_sessions(id)
    ON DELETE RESTRICT;

ALTER TABLE public.attendance
    ADD CONSTRAINT attendance_reviewed_by_fkey
    FOREIGN KEY (reviewed_by)
    REFERENCES public.profiles(id)
    ON DELETE RESTRICT;

ALTER TABLE public.attendance
    ADD CONSTRAINT attendance_marked_by_fkey
    FOREIGN KEY (marked_by)
    REFERENCES public.profiles(id)
    ON DELETE RESTRICT;

ALTER TABLE public.attendance
    ADD CONSTRAINT attendance_enrollment_date_unique
    UNIQUE (enrollment_id, attendance_date);

ALTER TABLE public.attendance
    ADD CONSTRAINT attendance_status_check
    CHECK (
        status IS NULL
        OR status IN ('present', 'absent', 'leave')
    );

ALTER TABLE public.attendance
    ADD CONSTRAINT attendance_review_status_check
    CHECK (
        review_status IN (
            'not_submitted',
            'submitted',
            'approved',
            'rejected'
        )
    );

ALTER TABLE public.attendance
    ADD CONSTRAINT attendance_submission_data_check
    CHECK (
        review_status NOT IN ('submitted', 'approved', 'rejected')
        OR (
            selfie_path IS NOT NULL
            AND BTRIM(selfie_path) <> ''
            AND submitted_at IS NOT NULL
        )
    );


-- =====================================================
-- 7. LEAVE REQUESTS
-- =====================================================

ALTER TABLE public.leave_requests
    ADD CONSTRAINT leave_requests_enrollment_student_fkey
    FOREIGN KEY (enrollment_id, student_id)
    REFERENCES public.enrollments(id, student_id)
    ON DELETE RESTRICT;

ALTER TABLE public.leave_requests
    ADD CONSTRAINT leave_requests_reviewed_by_fkey
    FOREIGN KEY (reviewed_by)
    REFERENCES public.profiles(id)
    ON DELETE RESTRICT;

ALTER TABLE public.leave_requests
    ADD CONSTRAINT leave_requests_reason_check
    CHECK (
        reason IN (
            'Illness',
            'Out of Station',
            'Emergency Leave'
        )
    );

ALTER TABLE public.leave_requests
    ADD CONSTRAINT leave_requests_status_check
    CHECK (
        request_status IN ('pending', 'approved', 'rejected')
    );

ALTER TABLE public.leave_requests
    ADD CONSTRAINT leave_requests_enrollment_date_unique
    UNIQUE (enrollment_id, leave_date);

ALTER TABLE public.leave_requests
    ADD CONSTRAINT leave_requests_review_metadata_check
    CHECK (
        (
            request_status = 'pending'
            AND reviewed_by IS NULL
            AND reviewed_at IS NULL
        )
        OR
        (
            request_status IN ('approved', 'rejected')
            AND reviewed_by IS NOT NULL
            AND reviewed_at IS NOT NULL
        )
    );


-- =====================================================
-- 8. ATTENDANCE CORRECTIONS
-- =====================================================

ALTER TABLE public.attendance_corrections
    ADD CONSTRAINT attendance_corrections_attendance_fkey
    FOREIGN KEY (attendance_id)
    REFERENCES public.attendance(id)
    ON DELETE RESTRICT;

ALTER TABLE public.attendance_corrections
    ADD CONSTRAINT attendance_corrections_corrected_by_fkey
    FOREIGN KEY (corrected_by)
    REFERENCES public.profiles(id)
    ON DELETE RESTRICT;

ALTER TABLE public.attendance_corrections
    ADD CONSTRAINT attendance_corrections_one_per_attendance
    UNIQUE (attendance_id);

ALTER TABLE public.attendance_corrections
    ADD CONSTRAINT attendance_corrections_old_status_check
    CHECK (old_status IN ('present', 'absent', 'leave'));

ALTER TABLE public.attendance_corrections
    ADD CONSTRAINT attendance_corrections_new_status_check
    CHECK (new_status IN ('present', 'absent', 'leave'));

ALTER TABLE public.attendance_corrections
    ADD CONSTRAINT attendance_corrections_different_status_check
    CHECK (old_status <> new_status);


-- =====================================================
-- 9. STUDENT REFERENCE PHOTOS
-- =====================================================

ALTER TABLE public.student_reference_photos
    ADD CONSTRAINT student_reference_photos_student_fkey
    FOREIGN KEY (student_id)
    REFERENCES public.students(id)
    ON DELETE RESTRICT;

ALTER TABLE public.student_reference_photos
    ADD CONSTRAINT student_reference_photos_uploaded_by_fkey
    FOREIGN KEY (uploaded_by)
    REFERENCES public.profiles(id)
    ON DELETE RESTRICT;

ALTER TABLE public.student_reference_photos
    ADD CONSTRAINT student_reference_photos_data_check
    CHECK (
        BTRIM(photo_path) <> ''
        AND photo_path = BTRIM(photo_path)
        AND BTRIM(academic_year) <> ''
        AND academic_year = BTRIM(academic_year)
    );

CREATE UNIQUE INDEX student_reference_photos_one_current_per_student
ON public.student_reference_photos (student_id)
WHERE is_current = TRUE;


-- =====================================================
-- 10. STUDENT AUTH OTPs
-- =====================================================

ALTER TABLE public.student_auth_otps
    ADD CONSTRAINT student_auth_otps_student_fkey
    FOREIGN KEY (student_id)
    REFERENCES public.students(id)
    ON DELETE RESTRICT;

ALTER TABLE public.student_auth_otps
    ADD CONSTRAINT student_auth_otps_created_by_fkey
    FOREIGN KEY (created_by)
    REFERENCES public.profiles(id)
    ON DELETE RESTRICT;

ALTER TABLE public.student_auth_otps
    ADD CONSTRAINT student_auth_otps_type_check
    CHECK (
        otp_type IN ('activation', 'password_reset')
    );

ALTER TABLE public.student_auth_otps
    ADD CONSTRAINT student_auth_otps_hash_check
    CHECK (
        BTRIM(otp_hash) <> ''
    );

ALTER TABLE public.student_auth_otps
    ADD CONSTRAINT student_auth_otps_expiry_check
    CHECK (expires_at > created_at);

ALTER TABLE public.student_auth_otps
    ADD CONSTRAINT student_auth_otps_used_at_check
    CHECK (
        used_at IS NULL
        OR used_at >= created_at
    );


-- =====================================================
-- 11. SUPPORTING INDEXES
-- =====================================================

CREATE INDEX idx_classes_teacher_id
ON public.classes (teacher_id);

CREATE INDEX idx_enrollments_class_id
ON public.enrollments (class_id);

CREATE INDEX idx_enrollments_student_id
ON public.enrollments (student_id);

CREATE INDEX idx_attendance_sessions_started_by
ON public.attendance_sessions (started_by);

CREATE INDEX idx_attendance_student_date
ON public.attendance (student_id, attendance_date);

CREATE INDEX idx_attendance_session_id
ON public.attendance (session_id);

CREATE INDEX idx_attendance_review_status_date
ON public.attendance (review_status, attendance_date);

CREATE INDEX idx_attendance_enrollment_student
ON public.attendance (enrollment_id, student_id);

CREATE INDEX idx_attendance_reviewed_by
ON public.attendance (reviewed_by);

CREATE INDEX idx_attendance_marked_by
ON public.attendance (marked_by);

CREATE INDEX idx_leave_requests_student_id
ON public.leave_requests (student_id);

CREATE INDEX idx_leave_requests_pending_date
ON public.leave_requests (request_status, leave_date)
WHERE request_status = 'pending';

CREATE INDEX idx_leave_requests_reviewed_by
ON public.leave_requests (reviewed_by);

CREATE INDEX idx_attendance_corrections_corrected_by
ON public.attendance_corrections (corrected_by);

CREATE INDEX idx_student_reference_photos_student_id
ON public.student_reference_photos (student_id);

CREATE INDEX idx_student_auth_otps_student_type
ON public.student_auth_otps (student_id, otp_type);


-- =====================================================
-- MIGRATION 003 COMPLETE
-- =====================================================

/*
====================================================
FILE SUMMARY: Migration 003 — Constraints & Indexes

Includes:
1. Adds primary and foreign key relationships.
2. Enforces unique student IDs and enrollment rules.
3. Validates student admission details and DOB.
4. Validates attendance session status and timestamps.
5. Validates attendance and leave request statuses.
6. Enforces leave review metadata consistency.
7. Validates attendance correction records.
8. Validates student reference photo records.
9. Validates OTP expiry and usage timestamps.
10. Adds supporting indexes for database queries.

Purpose:
Maintains database integrity, data consistency
and query performance across MASS tables.
====================================================
*/