
-- ============================================================
-- MASS MIGRATION 008
-- Teacher / Student / Auth Relationship Redesign
-- ============================================================

BEGIN;

-- ============================================================
-- 1. REQUIRED TABLES AND DATA SAFETY
-- ============================================================

DO $$
BEGIN
    IF to_regclass('public.teachers') IS NULL
       OR to_regclass('public.students') IS NULL
       OR to_regclass('public.profiles') IS NULL
       OR to_regclass('public.classes') IS NULL
       OR to_regclass('public.subjects') IS NULL
    THEN
        RAISE EXCEPTION 'Migration 008: required tables are missing';
    END IF;

    -- Auth links must point to real Auth users.
    IF EXISTS (
        SELECT 1
        FROM public.teachers t
        WHERE t.user_id IS NOT NULL
          AND NOT EXISTS (
              SELECT 1 FROM auth.users u WHERE u.id = t.user_id
          )
    ) THEN
        RAISE EXCEPTION 'Invalid teacher Auth user mapping';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.students s
        WHERE s.user_id IS NOT NULL
          AND NOT EXISTS (
              SELECT 1 FROM auth.users u WHERE u.id = s.user_id
          )
    ) THEN
        RAISE EXCEPTION 'Invalid student Auth user mapping';
    END IF;

    -- One Auth account cannot be both teacher and student.
    IF EXISTS (
        SELECT 1
        FROM public.teachers t
        JOIN public.students s ON s.user_id = t.user_id
        WHERE t.user_id IS NOT NULL
    ) THEN
        RAISE EXCEPTION 'Auth account linked to both teacher and student';
    END IF;

    -- Reject ambiguous teacher UUID mappings.
    IF EXISTS (
        SELECT 1
        FROM public.classes c
        JOIN public.teachers a ON a.id = c.teacher_id
        JOIN public.teachers b ON b.user_id = c.teacher_id
        WHERE a.id <> b.id
    ) OR EXISTS (
        SELECT 1
        FROM public.subjects s
        JOIN public.teachers a ON a.id = s.teacher_id
        JOIN public.teachers b ON b.user_id = s.teacher_id
        WHERE a.id <> b.id
    ) THEN
        RAISE EXCEPTION 'Ambiguous teacher UUID mapping found';
    END IF;

    -- Every old teacher Auth/Profile UUID must map to a teacher.
    IF EXISTS (
        SELECT 1
        FROM public.classes c
        WHERE c.teacher_id IS NOT NULL
          AND NOT EXISTS (
              SELECT 1
              FROM public.teachers t
              WHERE t.id = c.teacher_id
                 OR t.user_id = c.teacher_id
          )
    ) THEN
        RAISE EXCEPTION 'Unmapped class teacher reference found';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.subjects s
        WHERE s.teacher_id IS NOT NULL
          AND NOT EXISTS (
              SELECT 1
              FROM public.teachers t
              WHERE t.id = s.teacher_id
                 OR t.user_id = s.teacher_id
          )
    ) THEN
        RAISE EXCEPTION 'Unmapped subject teacher reference found';
    END IF;

    IF EXISTS (
        SELECT user_id
        FROM public.teachers
        WHERE user_id IS NOT NULL
        GROUP BY user_id
        HAVING COUNT(*) > 1
    ) THEN
        RAISE EXCEPTION 'Duplicate teacher Auth links found';
    END IF;

    IF EXISTS (
        SELECT user_id
        FROM public.students
        WHERE user_id IS NOT NULL
        GROUP BY user_id
        HAVING COUNT(*) > 1
    ) THEN
        RAISE EXCEPTION 'Duplicate student Auth links found';
    END IF;
END;
$$;


-- ============================================================
-- 2. REMOVE OLD CLASS TEACHER FOREIGN KEYS
-- ============================================================

DO $$
DECLARE
    v_name TEXT;
BEGIN
    FOR v_name IN
        SELECT DISTINCT con.conname
        FROM pg_constraint con
        JOIN pg_attribute a
          ON a.attrelid = con.conrelid
         AND a.attnum = ANY(con.conkey)
        WHERE con.conrelid = 'public.classes'::regclass
          AND con.contype = 'f'
          AND a.attname = 'teacher_id'
    LOOP
        EXECUTE format(
            'ALTER TABLE public.classes DROP CONSTRAINT %I',
            v_name
        );
    END LOOP;
END;
$$;


-- ============================================================
-- 3. REMOVE OLD SUBJECT TEACHER FOREIGN KEYS
-- ============================================================

DO $$
DECLARE
    v_name TEXT;
BEGIN
    FOR v_name IN
        SELECT DISTINCT con.conname
        FROM pg_constraint con
        JOIN pg_attribute a
          ON a.attrelid = con.conrelid
         AND a.attnum = ANY(con.conkey)
        WHERE con.conrelid = 'public.subjects'::regclass
          AND con.contype = 'f'
          AND a.attname = 'teacher_id'
    LOOP
        EXECUTE format(
            'ALTER TABLE public.subjects DROP CONSTRAINT %I',
            v_name
        );
    END LOOP;
END;
$$;


-- ============================================================
-- 4. CONVERT OLD TEACHER REFERENCES
-- ============================================================

-- Convert only values that are not already teachers.id.

UPDATE public.classes c
SET teacher_id = t.id
FROM public.teachers t
WHERE c.teacher_id = t.user_id
  AND c.teacher_id IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM public.teachers existing
      WHERE existing.id = c.teacher_id
  );

UPDATE public.subjects s
SET teacher_id = t.id
FROM public.teachers t
WHERE s.teacher_id = t.user_id
  AND s.teacher_id IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM public.teachers existing
      WHERE existing.id = s.teacher_id
  );


-- ============================================================
-- 5. NEW CLASS AND SUBJECT FOREIGN KEYS
-- ============================================================

ALTER TABLE public.classes
ADD CONSTRAINT classes_teacher_id_fkey
FOREIGN KEY (teacher_id)
REFERENCES public.teachers(id)
ON DELETE RESTRICT;

ALTER TABLE public.subjects
ADD CONSTRAINT subjects_teacher_id_fkey
FOREIGN KEY (teacher_id)
REFERENCES public.teachers(id)
ON DELETE RESTRICT;


-- ============================================================
-- 6. TEACHER AUTH RELATIONSHIP
-- ============================================================

DO $$
DECLARE
    v_name TEXT;
BEGIN
    FOR v_name IN
        SELECT DISTINCT con.conname
        FROM pg_constraint con
        JOIN pg_attribute a
          ON a.attrelid = con.conrelid
         AND a.attnum = ANY(con.conkey)
        WHERE con.conrelid = 'public.teachers'::regclass
          AND con.contype = 'f'
          AND a.attname = 'user_id'
    LOOP
        EXECUTE format(
            'ALTER TABLE public.teachers DROP CONSTRAINT %I',
            v_name
        );
    END LOOP;
END;
$$;

ALTER TABLE public.teachers
ALTER COLUMN user_id DROP NOT NULL;

ALTER TABLE public.teachers
ALTER COLUMN role DROP DEFAULT;

ALTER TABLE public.teachers
ADD CONSTRAINT teachers_user_id_fkey
FOREIGN KEY (user_id)
REFERENCES auth.users(id)
ON DELETE SET NULL;

CREATE UNIQUE INDEX IF NOT EXISTS
teachers_user_id_unique_idx
ON public.teachers(user_id)
WHERE user_id IS NOT NULL;


-- ============================================================
-- 7. STUDENT AUTH RELATIONSHIP
-- ============================================================

DO $$
DECLARE
    v_name TEXT;
BEGIN
    FOR v_name IN
        SELECT DISTINCT con.conname
        FROM pg_constraint con
        JOIN pg_attribute a
          ON a.attrelid = con.conrelid
         AND a.attnum = ANY(con.conkey)
        WHERE con.conrelid = 'public.students'::regclass
          AND con.contype = 'f'
          AND a.attname = 'user_id'
    LOOP
        EXECUTE format(
            'ALTER TABLE public.students DROP CONSTRAINT %I',
            v_name
        );
    END LOOP;
END;
$$;

ALTER TABLE public.students
ALTER COLUMN user_id DROP NOT NULL;

ALTER TABLE public.students
ADD CONSTRAINT students_user_id_fkey
FOREIGN KEY (user_id)
REFERENCES auth.users(id)
ON DELETE SET NULL;

CREATE UNIQUE INDEX IF NOT EXISTS
students_user_id_unique_idx
ON public.students(user_id)
WHERE user_id IS NOT NULL;


-- ============================================================
-- 8. PROFILES ROLE
-- ============================================================

ALTER TABLE public.profiles
ALTER COLUMN role DROP DEFAULT;


-- ============================================================
-- 9. TEACHER ROLE AND ASSIGNMENT PROTECTION
-- ============================================================

CREATE OR REPLACE FUNCTION public.protect_mass_teacher_role()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
    IF (
        NEW.role IS DISTINCT FROM 'teacher'
        OR NEW.is_active IS DISTINCT FROM TRUE
    )
    AND (
        EXISTS (
            SELECT 1
            FROM public.subjects s
            WHERE s.teacher_id = OLD.id
        )
        OR EXISTS (
            SELECT 1
            FROM public.classes c
            WHERE c.teacher_id = OLD.id
        )
    )
    THEN
        RAISE EXCEPTION
            'Cannot deactivate or change role: teacher has active assignments';
    END IF;

    RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.protect_mass_teacher_role()
FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS trg_protect_mass_teacher_role
ON public.teachers;

CREATE TRIGGER trg_protect_mass_teacher_role
BEFORE UPDATE OF role, is_active
ON public.teachers
FOR EACH ROW
EXECUTE FUNCTION public.protect_mass_teacher_role();


-- ============================================================
-- 10. FINAL VERIFICATION
-- ============================================================

DO $$
DECLARE
    v_count INTEGER;
    v_nullable TEXT;
BEGIN
    SELECT is_nullable INTO v_nullable
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'teachers'
      AND column_name = 'user_id';

    IF v_nullable <> 'YES' THEN
        RAISE EXCEPTION 'teachers.user_id must be nullable';
    END IF;

    SELECT is_nullable INTO v_nullable
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'students'
      AND column_name = 'user_id';

    IF v_nullable <> 'YES' THEN
        RAISE EXCEPTION 'students.user_id must be nullable';
    END IF;

    IF (
        SELECT column_default
        FROM information_schema.columns
        WHERE table_schema = 'public'
          AND table_name = 'teachers'
          AND column_name = 'role'
    ) IS NOT NULL THEN
        RAISE EXCEPTION 'teachers.role must not have a default';
    END IF;

    SELECT COUNT(*) INTO v_count
    FROM public.subjects
    WHERE subject_name IN (
        'English',
        'Urdu',
        'Mathematics',
        'Science',
        'Islamiat',
        'Social Studies'
    );

    IF v_count <> 6 THEN
        RAISE EXCEPTION
            'Expected six original subjects, found %', v_count;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'public.teachers'::regclass
          AND conname = 'teachers_user_id_fkey'
          AND confrelid = 'auth.users'::regclass
          AND confdeltype = 'n'
    ) THEN
        RAISE EXCEPTION 'Teacher Auth FK verification failed';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'public.students'::regclass
          AND conname = 'students_user_id_fkey'
          AND confrelid = 'auth.users'::regclass
          AND confdeltype = 'n'
    ) THEN
        RAISE EXCEPTION 'Student Auth FK verification failed';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'public.classes'::regclass
          AND conname = 'classes_teacher_id_fkey'
          AND confrelid = 'public.teachers'::regclass
          AND confdeltype = 'r'
    ) THEN
        RAISE EXCEPTION 'Class teacher FK verification failed';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conrelid = 'public.subjects'::regclass
          AND conname = 'subjects_teacher_id_fkey'
          AND confrelid = 'public.teachers'::regclass
          AND confdeltype = 'r'
    ) THEN
        RAISE EXCEPTION 'Subject teacher FK verification failed';
    END IF;
END;
$$;

COMMIT;

-- ============================================================
-- END MIGRATION 008
-- ============================================================
