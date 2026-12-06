-- =====================================================
-- MASS MIGRATION 001
-- Create Secondary User Profiles Table
-- =====================================================

CREATE TABLE public.profiles (

    -- Same UUID as Supabase Auth user when an Auth account exists
    id UUID PRIMARY KEY
        REFERENCES auth.users(id)
        ON DELETE CASCADE,

    -- User's display name
    full_name TEXT NOT NULL,

    -- Email associated with the Auth account
    email TEXT NOT NULL,

    -- Explicitly assigned role only ('teacher' or 'student');
    -- NULL until explicitly assigned/linked. Never defaulted.
    role TEXT
        CONSTRAINT profiles_role_check
        CHECK (
            role IS NULL
            OR role IN ('teacher', 'student')
        ),

    -- Profile creation timestamp
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),

    -- Name cannot be empty or contain outer whitespace
    CONSTRAINT profiles_full_name_check
        CHECK (
            BTRIM(full_name) <> ''
            AND full_name = BTRIM(full_name)
        ),

    -- Email cannot be empty or contain outer whitespace
    CONSTRAINT profiles_email_check
        CHECK (
            BTRIM(email) <> ''
            AND email = BTRIM(email)
        )
);


-- Email uniqueness is case-insensitive.
CREATE UNIQUE INDEX profiles_email_lower_unique
ON public.profiles (LOWER(email));


-- =====================================================
-- END OF MASS MIGRATION 001
-- =====================================================

/*
====================================================
FILE SUMMARY: Migration 001 — Secondary Profiles

Includes:
1. Creates the secondary public.profiles table.
2. Links profiles.id with auth.users(id) ON DELETE CASCADE.
3. Allows explicit 'teacher' or 'student' roles or NULL
   before explicit assignment (no default role).
4. Validates full name and email.
5. Enforces case-insensitive unique email.

Purpose:
Provides secondary account/display metadata for
authenticated Supabase Auth users without acting as
the primary source of truth for teachers or students.
====================================================
*/