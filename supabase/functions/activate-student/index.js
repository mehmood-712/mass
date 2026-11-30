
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

// Student ID validation
function isValidStudentId(value) {
  return (
    typeof value === "string" &&
    /^MASS-01-[0-9]{2}-[0-9]{4}-[0-9]{3,}$/.test(value)
  );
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
    return sendResponse(
      { error: "Method not allowed." },
      405
    );
  }

  try {
    // Read server environment variables
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const serviceRoleKey = Deno.env.get(
      "SUPABASE_SERVICE_ROLE_KEY"
    );

    if (!supabaseUrl || !serviceRoleKey) {
      throw new Error("Server configuration is missing.");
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

    // Validate request body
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

    const {
      permanent_student_id,
      otp,
      new_password,
    } = body;

    // Validate permanent Student ID
    if (!isValidStudentId(permanent_student_id)) {
      return sendResponse(
        { error: "Invalid Student ID." },
        400
      );
    }

    // Validate 4-digit OTP
    if (
      typeof otp !== "string" ||
      !/^[0-9]{4}$/.test(otp)
    ) {
      return sendResponse(
        { error: "Invalid OTP format." },
        400
      );
    }

    // Validate new password
    if (
      typeof new_password !== "string" ||
      new_password.length < 8 ||
      new_password.length > 72
    ) {
      return sendResponse(
        {
          error: "Password must contain 8 to 72 characters.",
        },
        400
      );
    }

    // Create Supabase admin client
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

    // Verify and consume activation OTP
    const {
      data: authUserId,
      error: otpError,
    } = await adminClient.rpc(
      "verify_student_activation_otp",
      {
        _permanent_student_id: permanent_student_id,
        _otp: otp,
      }
    );

    if (otpError || !isValidUuid(authUserId)) {
      return sendResponse(
        {
          error: "Invalid or expired activation OTP.",
        },
        400
      );
    }

    // Set the student's new password
    const {
      error: passwordError,
    } = await adminClient.auth.admin.updateUserById(
      authUserId,
      {
        password: new_password,
      }
    );

    if (passwordError) {
      console.error(
        "Password setup error:",
        passwordError
      );

      return sendResponse(
        {
          error:
            "Password setup failed. Contact your teacher for a new OTP.",
        },
        500
      );
    }

    // Return successful activation response
    return sendResponse({
      success: true,
      message: "Student account activated successfully.",
    });

  } catch (error) {
    console.error(
      "Student activation error:",
      error
    );

    return sendResponse(
      {
        error: "Unable to activate student account.",
      },
      500
    );
  }
});
