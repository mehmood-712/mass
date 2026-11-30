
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

  try {
    // Read server environment variables
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
    const serviceRoleKey = Deno.env.get(
      "SUPABASE_SERVICE_ROLE_KEY"
    );

    if (!supabaseUrl || !anonKey || !serviceRoleKey) {
      throw new Error("Server configuration is missing.");
    }

    // Verify teacher authorization header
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

    // Create admin client
    const adminClient = createClient(
      supabaseUrl,
      serviceRoleKey,
      {
        auth: {
          autoRefreshToken: false,
          persistSession: false,
        },
      }
    );

    // Verify logged-in teacher
    const {
      data: { user },
      error: authError,
    } = await teacherClient.auth.getUser(token);

    if (authError || !user) {
      return sendResponse({ error: "Invalid login." }, 401);
    }

    // Verify teacher role
    const { data: profile, error: profileError } =
      await adminClient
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
      return sendResponse(
        { error: "Invalid JSON request." },
        400
      );
    }

    if (
      body === null ||
      typeof body !== "object" ||
      Array.isArray(body)
    ) {
      return sendResponse(
        { error: "Invalid request body." },
        400
      );
    }

    const studentId = body.student_id;

    if (!isValidUuid(studentId)) {
      return sendResponse(
        { error: "Invalid student ID." },
        400
      );
    }

    // Find active student with an Auth account
    const { data: student, error: studentError } =
      await adminClient
        .from("students")
        .select("id, is_active, user_id, permanent_student_id")
        .eq("id", studentId)
        .single();

    if (studentError || !student) {
      return sendResponse(
        { error: "Student not found." },
        404
      );
    }

    if (!student.is_active || !student.user_id) {
      return sendResponse(
        { error: "Student is inactive or has no account." },
        409
      );
    }

    // Find student's current enrollment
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

    // Verify teacher owns the student's current class
    const { data: classRecord, error: classError } =
      await adminClient
        .from("classes")
        .select("teacher_id")
        .eq("id", enrollment.class_id)
        .single();

    if (classError || classRecord?.teacher_id !== user.id) {
      return sendResponse(
        { error: "You are not authorized for this student." },
        403
      );
    }

    // Generate password reset OTP through database function
    const { data: resetOtp, error: otpError } =
      await teacherClient.rpc(
        "generate_student_password_reset_otp",
        {
          _student_id: student.id,
        }
      );

    if (otpError || typeof resetOtp !== "string") {
      console.error("Reset OTP generation error:", otpError);

      return sendResponse(
        { error: "Unable to generate password reset OTP." },
        500
      );
    }

    // Return OTP to teacher
    return sendResponse({
      success: true,
      permanent_student_id: student.permanent_student_id,
      reset_otp: resetOtp,
      expires_in_minutes: 10,
    });

  } catch (error) {
    console.error("Generate reset OTP error:", error);

    return sendResponse(
      { error: "Unable to generate password reset OTP." },
      500
    );
  }
});
