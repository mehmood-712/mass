
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

// CORS configuration
const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers":
    "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

// Response helper
function sendResponse(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      ...corsHeaders,
      "Content-Type": "application/json",
    },
  });
}

// UUID validation
function isValidUuid(value) {
  return (
    typeof value === "string" &&
    /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(
      value
    )
  );
}

Deno.serve(async (request) => {
  // Handle browser preflight request
  if (request.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  if (request.method !== "POST") {
    return sendResponse({ error: "Method not allowed." }, 405);
  }

  let adminClient = null;
  let studentAuthId = null;
  let studentId = null;

  try {
    // Read server environment variables
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
    const serviceRoleKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");

    if (!supabaseUrl || !anonKey || !serviceRoleKey) {
      throw new Error("Required server configuration is missing.");
    }

    // Verify authorization header
    const authHeader = request.headers.get("Authorization");

    if (
      typeof authHeader !== "string" ||
      !authHeader.startsWith("Bearer ")
    ) {
      return sendResponse(
        { error: "Authentication required." },
        401
      );
    }

    const token = authHeader.substring(7).trim();

    if (token.length === 0) {
      return sendResponse({ error: "Invalid login." }, 401);
    }

    // Create teacher-authenticated client
    const teacherClient = createClient(supabaseUrl, anonKey, {
      global: {
        headers: {
          Authorization: `Bearer ${token}`,
        },
      },
    });

    // Create server admin client
    adminClient = createClient(supabaseUrl, serviceRoleKey, {
      auth: {
        autoRefreshToken: false,
        persistSession: false,
      },
    });

    // Verify teacher authentication
    const {
      data: { user },
      error: authError,
    } = await teacherClient.auth.getUser(token);

    if (authError || !user) {
      return sendResponse({ error: "Invalid login." }, 401);
    }

    // Verify teacher role
    const { data: profile, error: profileError } = await adminClient
      .from("profiles")
      .select("role")
      .eq("id", user.id)
      .single();

    if (profileError || profile?.role !== "teacher") {
      return sendResponse(
        { error: "Teacher access required." },
        403
      );
    }

    // Parse request body
    let body;

    try {
      body = await request.json();
    } catch {
      return sendResponse({ error: "Invalid JSON request." }, 400);
    }

    // Validate request body
    if (
      body === null ||
      typeof body !== "object" ||
      Array.isArray(body)
    ) {
      return sendResponse({ error: "Invalid request body." }, 400);
    }

    studentId = body.student_id;

    if (!isValidUuid(studentId)) {
      return sendResponse({ error: "Invalid student ID." }, 400);
    }

    // Fetch student details
    const { data: student, error: studentError } = await adminClient
      .from("students")
      .select("id, permanent_student_id, full_name, is_active, user_id")
      .eq("id", studentId)
      .single();

    if (studentError || !student) {
      return sendResponse({ error: "Student not found." }, 404);
    }

    if (!student.is_active || student.user_id !== null) {
      return sendResponse(
        { error: "Student is inactive or already has an account." },
        409
      );
    }

    // Verify student's current enrollment
    const { data: enrollment, error: enrollmentError } =
      await adminClient
        .from("enrollments")
        .select("class_id")
        .eq("student_id", student.id)
        .eq("is_current", true)
        .single();

    if (enrollmentError || !enrollment) {
      return sendResponse(
        { error: "Current enrollment not found." },
        404
      );
    }

    // Verify class ownership
    const { data: classRecord, error: classError } = await adminClient
      .from("classes")
      .select("id, teacher_id")
      .eq("id", enrollment.class_id)
      .single();

    if (classError || classRecord?.teacher_id !== user.id) {
      return sendResponse(
        { error: "You are not authorized for this student." },
        403
      );
    }

    // Generate internal synthetic email
    // This is not a real student email address.
    const syntheticEmail =
      `${student.permanent_student_id.toLowerCase()}@students.mass.invalid`;

    // Generate random temporary password
    const temporaryPassword = `${crypto.randomUUID()}Aa1!`;

    // Create Supabase Auth account
    const { data: authData, error: createError } =
      await adminClient.auth.admin.createUser({
        email: syntheticEmail,
        password: temporaryPassword,
        email_confirm: true,
        user_metadata: {
          full_name: student.full_name,
          account_type: "student",
        },
      });

    if (createError || !authData.user) {
      throw new Error(
        createError?.message || "Account creation failed."
      );
    }

    studentAuthId = authData.user.id;

    // Link Auth account with student record
    const { data: linkedStudent, error: linkError } =
      await adminClient
        .from("students")
        .update({ user_id: studentAuthId })
        .eq("id", student.id)
        .is("user_id", null)
        .select("id")
        .single();

    if (linkError || !linkedStudent) {
      throw new Error("Could not link student account.");
    }

    // Generate activation OTP using teacher's authenticated client
    const { data: activationOtp, error: otpError } =
      await teacherClient.rpc("generate_student_activation_otp", {
        _student_id: student.id,
      });

    if (otpError || typeof activationOtp !== "string") {
      throw new Error("Could not generate activation OTP.");
    }

    // Return activation details to teacher
    return sendResponse({
      success: true,
      permanent_student_id: student.permanent_student_id,
      activation_otp: activationOtp,
      expires_in_minutes: 10,
    });

  } catch (error) {
    // Attempt cleanup if account creation fails
    if (adminClient && studentAuthId) {
      try {
        // Unlink only if this Auth account is linked to this student
        if (studentId) {
          await adminClient
            .from("students")
            .update({ user_id: null })
            .eq("id", studentId)
            .eq("user_id", studentAuthId);
        }

        // Delete newly created Auth account
        await adminClient.auth.admin.deleteUser(studentAuthId);

      } catch (cleanupError) {
        console.error("Account cleanup error:", cleanupError);
      }
    }

    console.error("Create student account error:", error);

    return sendResponse(
      { error: "Unable to create student account." },
      500
    );
  }
});
