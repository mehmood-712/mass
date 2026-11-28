
-- =====================================================
-- MASS MIGRATION 001
-- Create User Profiles Table
-- =====================================================

CREATE TABLE public.profiles (

    -- Same UUID as Supabase Auth user
    id UUID PRIMARY KEY
        REFERENCES auth.users(id)
        ON DELETE CASCADE,

    -- User's display name
    full_name TEXT NOT NULL,

    -- Email associated with the Auth account
    email TEXT NOT NULL,

    -- MASS supports only Teacher and Student roles
    role TEXT NOT NULL
        CONSTRAINT profiles_role_check
        CHECK (role IN ('teacher', 'student')),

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
-- Example: user@example.com and USER@example.com
-- cannot exist as separate profile emails.

CREATE UNIQUE INDEX profiles_email_lower_unique
ON public.profiles (LOWER(email));


-- =====================================================
-- END OF MASS MIGRATION 001
-- =====================================================

/* 
====================================================
FILE SUMMARY: Migration 001 — Profiles

Includes:
1. Creates the profiles table.
2. Links profiles with Supabase Auth users.
3. Defines teacher and student roles.
4. Validates full name and email.
5. Enforces case-insensitive unique email.
6. Sets profile creation timestamp.

Purpose:
Establishes the user profile and role foundation
for the MASS application.
====================================================
*/