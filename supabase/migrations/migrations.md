Migration 001 — Create User Profiles Table
File Name: 202611250001_create_profiles.sql

Purpose: MASS application ke users ke profiles aur roles ke liye base table create karna.

Database Output / Functionality:
1. public.profiles table create karti hai.
2. id — UUID primary key hai aur Supabase auth.users(id) se linked hai.
3. Auth user delete hone par uska profile automatically delete hota hai (ON DELETE CASCADE).
4. full_name — user ka full name store karta hai.
5. email — Auth account se associated email store karta hai.
6. role — sirf teacher ya student allow karta hai.
7. created_at — profile creation ka timestamp automatically save karta hai.
8. Full name empty nahi ho sakta aur uske start/end par extra spaces allowed nahi hain.
9. Email empty nahi ho sakti aur uske start/end par extra spaces allowed nahi hain.
10. LOWER(email) par unique index banata hai, jis se email case-insensitive unique rehti hai.
Final Output:
- 1 table created: profiles
- 1 primary key
- 1 foreign key relationship with auth.users
- 3 data validation constraints (role, name, email)
- 1 unique index for email
Important Note:
- Is migration mein koi RLS policy, trigger ya custom function create nahi hota.
- role column mein koi default value define nahi ki gayi.

File 1: 202611250001_create_profiles.sql
A. File identification
- Folder path: supabase/migrations (project migrations folder)
- Filename: 202611250001_create_profiles.sql
- Current migration/component: Migration 001 (public.profiles table)
B. Existing problem
- profiles table mein role ka check constraint sirf 'teacher' aur 'student' allow karta hai, lekin jab naya Auth user banta hai aur us ka role abhi explicitly assign/link nahi hua, to role ko temporarily NULL rakhne ki gunjaish nahi thi.
- profiles ko secondary/common account table rakhne ke liye zaroori hai ke role tab tak NULL rahe jab tak teacher/student primary record ya explicit trusted assignment ke zariye role set na ho.
C. Required changes
- profiles_role_check ko update karein taake role IS NULL OR role IN ('teacher', 'student') allow ho, aur koi default role set na ho.
- email par @mass.com domain ya general non-empty trimmed email constraint ko preserve karein (teachers ke liye @mass.com aur students/accounts ke liye valid non-empty email).
E. Change summary
- File changed: 202611250001_create_profiles.sql
- Database object changed: public.profiles (profiles_role_check constraint)
- Previous behavior: role was NOT NULL restricted strictly to 'teacher' or 'student' with no NULL state before role assignment.
- New behavior: role is nullable until explicitly assigned ('teacher' or 'student') and has no default role.
- Dependent files/components: Migration 004 (handle_new_user), Migration 007 (sync_teacher_to_profile), and Auth linking workflows.

------------------------------------------------------------------------------------------------------------------------------

Migration 002 — Create Core Tables and Supporting Workflow Tables
File Name: 202611250002_create_core_tables.sql

Purpose: MASS ke student management, class management, attendance aur student authentication workflows ke liye core database tables create karna.

Database Output / Functionality:

1. Legacy Students Table
- Agar purani students table mojood ho aur students_legacy mojood na ho, to purani table ka naam students_legacy kar deti hai.
- Agar dono tables mojood hon, to exception generate karti hai.
- Agar legacy table pehle se preserved ho ya available na ho, to notice deti hai.
2. Classes Table — classes
- Class ka naam, section aur academic year store karti hai.
- teacher_id mein assigned teacher ki UUID store hoti hai.
- Creation timestamp automatically save hota hai.
3. Students Table — students
- Student ka login account user_id se link karne ki provision rakhti hai; initially NULL ho sakta hai.
- Permanent Student ID aur uske components store karti hai.
- School code ka default 01 hai.
- Student ki personal information store karti hai: name, father name, DOB aur gender.
- Parent contact number, home address aur admission date store karti hai.
- is_active ka default true hai.
4. Enrollments Table — enrollments
- Student ko class aur academic year ke saath associate karti hai.
- Student ka roll number store karti hai.
- is_current se current enrollment identify hoti hai; default true hai.
- Roll number TEXT type mein rakha gaya hai.
5. Student ID Counters — student_id_counters
- Admission class aur enrollment year ke hisaab se Student ID sequence maintain karne ke liye table create karti hai.
- last_sequence_number ka default 0 hai.
6. Attendance Sessions — attendance_sessions
- Class-wise attendance session create karne ka database structure deti hai.
- Attendance date, academic year aur session start karne wale teacher ki UUID store karti hai.
- Session start time automatically record hota hai.
- Student submission opening time, deadline aur finalization time ke fields rakhti hai.
- session_status ka default open hai.
7. Attendance Table — attendance
- Student, enrollment aur attendance session ke saath attendance record associate karti hai.
- Attendance date aur final status store karti hai: present, absent, leave ya temporarily NULL.
- Daily selfie ka storage path aur submission time store karti hai.
- Selfie review status ka default not_submitted hai.
- Reviewer aur attendance mark karne wale ki UUID aur timestamps store karti hai.
- marked_at nullable hai.
8. Leave Requests — leave_requests
- Student ki leave date aur reason store karti hai.
- Leave request status ka default pending hai.
- Request review karne wale teacher ki UUID aur review timestamp store karti hai.
9. Attendance Corrections — attendance_corrections
- Attendance ki old aur new status store karti hai.
- Correction karne wale ki UUID aur correction timestamp record karti hai.
- Attendance correction history maintain karti hai.
10. Student Reference Photos — student_reference_photos
- Student ki reference photo ka storage path aur academic year store karti hai.
- Photo upload karne wale ki UUID aur upload timestamp record karti hai.
- is_current se current reference photo identify hoti hai; default true hai.
11. Student Authentication OTPs — student_auth_otps
- Student activation aur password reset OTP records store karti hai.
- OTP type, secure hash, expiry time aur used time store karti hai.
- OTP create karne wale ki UUID aur creation timestamp record karti hai.
- Plain OTP ke bajaye hash store karne ka design rakha gaya hai.
Final Output:
11 tables created
- 1 legacy table rename workflow.
- 10 new core/supporting tables.
- UUID-based primary keys.
- Foreign key columns ki provision, jin ki actual FK constraints Migration 003 mein add honi hain.
- Attendance aur student authentication workflows ke liye initial database structure.
Important Notes:
- Is migration mein RLS policies, triggers aur custom functions create nahi hotay.
- Is migration mein columns ke foreign key relationships abhi formally define nahi kiye gaye; unke liye Migration 003 relevant hai.
- Is migration mein detailed validation constraints aur unique indexes bhi abhi define nahi kiye gaye.

File 2: 202611250002_create_core_tables.sql
A. File identification
- Folder path: supabase/migrations
- Filename: 202611250002_create_core_tables.sql
- Current migration/component: Migration 002 (Core & supporting workflow tables)
B. Existing problem
- Is file mein students aur baqi core tables ka structure pehle hi primary entities (students.id UUID PK, user_id nullable for unlinked/CSV-imported students) ke mutabiq banaya gaya hai, aur classes.teacher_id ka foreign key constraint Migration 003 mein aata hai.
C. Required changes
- Is file mein koi change nahi — kyunki students pehle hi apni independent id (UUID PRIMARY KEY) aur nullable user_id ke saath create hoti hai, aur classes.teacher_id ki FK definition Migration 003 aur 007 ke mutabiq handle ki jaati hai.
E. Change summary
- File: 202611250002_create_core_tables.sql — Is file mein koi change nahi.
- Reason: Table definitions aur nullable students.user_id pehle hi required architecture ke mutabiq hain; foreign keys aur constraints Migration 003 aur 007 mein manage hotay hain.

------------------------------------------------------------------------------------------------------------------------------

Migration 003 — Constraints and Indexes
File Name: 202611250003_add_constraints_indexes.sql

Purpose: MASS database ki existing tables par foreign keys, validation rules, uniqueness rules aur performance indexes add karna, taake data consistent aur reliable rahe.
Database Output / Functionality
1. Classes Table
- teacher_id ko profiles.id ke saath foreign key se link karti hai.
- Teacher profile delete hone par assigned class delete nahi hoti (ON DELETE RESTRICT).
- Class name, section aur academic year ka combination unique rakhti hai.
- Class ID aur academic year ka combined unique constraint banati hai.
- Class name, section aur academic year empty ya outer whitespace wale nahi ho sakte.
2. Students Table
- user_id unique rakhti hai, yani ek Auth profile ek hi student record se link ho sakti hai.
- user_id ko profiles.id se link karti hai.
- Profile delete hone par student record delete nahi hota; user_id NULL ho jata hai.
- School code, admission class, enrollment year aur sequence number ka combination unique rakhti hai.
- School code sirf 01 allow karti hai.
- Initial admission class exactly two digits honi chahiye.
- Enrollment year 1900–9999 ke darmiyan hona chahiye.
- Student sequence number zero se greater hona chahiye.
- Permanent Student ID ka format validate karti hai:
MASS-01-05-2026-001
- Gender sirf male, female, other allow karti hai.
- Student name, father name, parent contact aur home address empty ya outer whitespace wale nahi ho sakte.
- Date of birth admission date se baad ki nahi ho sakti.
3. Enrollments Table
- Student ko students.id se link karti hai.
- Class aur academic year ko combined foreign key se classes table se link karti hai.
- Ek class mein same roll number dobara use nahi ho sakta.
- Enrollment ID aur student ID ka combined unique constraint banati hai.
- Academic year aur roll number empty ya outer whitespace wale nahi ho sakte.
- Partial unique index ke through ek student ki sirf one current enrollment allow karti hai.
4. Student ID Counters Table
- Admission class aur enrollment year ka combination unique rakhti hai.
- Admission class exactly two digits honi chahiye.
- Enrollment year 1900–9999 ke darmiyan hona chahiye.
- Last sequence number negative nahi ho sakta.
5. Attendance Sessions Table
- Class aur academic year ko classes table se link karti hai.
- started_by ko teacher profile se link karti hai.
- Ek class ke liye ek date par sirf one attendance session allow karti hai.
- Session status sirf open, first_submitted, finalized ho sakta hai.
- Deadline session start time se baad honi chahiye.
- First submission time session start aur deadline ke darmiyan hona chahiye.
- Finalized session ke liye finalized_at required hai.
- Non-finalized session mein finalized_at NULL hona chahiye.
- first_submitted status ke liye first_submission_at required hai.
6. Attendance Table
- Enrollment aur student ko combined foreign key se link karti hai, taake attendance kisi doosre student ke enrollment ke saath associate na ho.
- session_id ko attendance session se link karti hai.
- reviewed_by aur marked_by ko profiles se link karti hai.
- Ek enrollment ki ek date par sirf one attendance record allow karti hai.
- Attendance status sirf present, absent, leave ya NULL ho sakta hai.
- Review status sirf not_submitted, submitted, approved, rejected ho sakta hai.
- Submitted, approved ya rejected attendance ke liye selfie path aur submission timestamp required hain.
7. Leave Requests Table
- Student aur enrollment ko combined foreign key se link karti hai.
- Reviewer ko profiles.id se link karti hai.
- Leave reasons sirf ye three allow karti hai:
  - Illness
  - Out of Station
  - Emergency Leave
- Request status sirf pending, approved, rejected allow karti hai.
- Ek enrollment ki ek date par sirf one leave request allow karti hai.
- Pending request mein reviewer aur review time NULL hone chahiye.
- Approved/rejected request mein reviewer aur review time required hain.
8. Attendance Corrections Table
- Correction record ko attendance record se link karti hai.
- Correction karne wale ko profiles se link karti hai.
- Ek attendance record ki sirf one correction allow karti hai.
- Old aur new status sirf present, absent, leave ho sakte hain.
- Old aur new status same nahi ho sakte.
9. Student Reference Photos Table
- Reference photo ko student record se link karti hai.
- Upload karne wale ko profiles se link karti hai.
- Photo path aur academic year empty ya outer whitespace wale nahi ho sakte.
- Partial unique index ke through ek student ki sirf one current reference photo allow karti hai.
10. Student Auth OTPs Table
- OTP record ko student se link karti hai.
- OTP create karne wale ko profiles se link karti hai.
- OTP type sirf activation aur password_reset allow karti hai.
- OTP hash empty nahi ho sakta.
- OTP expiry time creation time se baad hona chahiye.
- Used timestamp creation time se pehle nahi ho sakta.
11. Supporting Indexes
Queries ko efficient banane ke liye indexes create karti hai:
- Classes: teacher_id
- Enrollments: class_id, student_id
- Attendance sessions: started_by
- Attendance: student_id + attendance_date, session_id, review_status + attendance_date, enrollment_id + student_id, reviewed_by, marked_by
- Leave requests: student_id, pending requests by date, reviewed_by
- Attendance corrections: corrected_by
- Student reference photos: student_id
- Student OTPs: student_id + otp_type
Final Output
Database integrity rules added
- 10 existing tables par constraints add kiye.
- Foreign key relationships establish kiye.
- Unique constraints aur partial unique indexes add kiye.
- Student ID format validation implement ki.
- Attendance, leave, correction aur OTP validation rules implement kiye.
- Supporting indexes create kiye.
Important Notes
- Is migration mein koi new table create nahi hoti.
- Koi RLS policy, trigger ya custom function create nahi hota.
- Is migration mein profiles table ke saath multiple foreign key dependencies establish hoti hain.
- Attendance ka marked_at nullable hi rehta hai.
- Ye migration data integrity enforce karti hai; teacher/student permissions Migration 004 mein define hoti hain.

File 3: 202611250003_add_constraints_indexes.sql
A. File identification
- Folder path: supabase/migrations
- Filename: 202611250003_add_constraints_indexes.sql
- Current migration/component: Migration 003 (Constraints & indexes)
B. Existing problem
- classes_teacher_id_fkey public.profiles(id) ko reference kar raha tha, jabke classes.teacher_id ko primary public.teachers(id) ko reference karna chahiye.
- students_user_id_fkey public.profiles(id) ko reference kar raha tha; student record ka Auth link auth.users(id) (ON DELETE SET NULL) hona chahiye taake student primary record profiles par depend na kare.
C. Required changes
- classes_teacher_id_fkey ko REFERENCES public.teachers(id) ON DELETE RESTRICT par set karein (aur public.teachers maujood na ho to guard ke saath create karein taake execution order safe rahe).
- students_user_id_fkey ko REFERENCES auth.users(id) ON DELETE SET NULL par set karein.
E. Change summary
- File changed: 202611250003_add_constraints_indexes.sql
- Database objects changed: classes_teacher_id_fkey, students_user_id_fkey
- Previous behavior: Both referenced public.profiles(id).
- New behavior: classes_teacher_id_fkey references public.teachers(id) (with guard if teachers is created in Migration 007) and students_user_id_fkey references auth.users(id) ON DELETE SET NULL.
- Dependent files/components: classes, students, Migration 004, Migration 006, Migration 007.

--------------------------------------------------------------------------------------------------------------------

Migration 004 — Row Level Security, Permissions, Helper Functions and Auth Trigger
File Name: 202611250004_setup_rls_policies.sql

Purpose: MASS database mein Teacher aur Student ke access rules, data security, helper functions, table permissions aur automatic Auth profile creation implement karna.
Database Output / Functionality
1. Helper Functions — 6 Functions

Ye functions logged-in user ki identity aur class/student relationships verify karte hain:
1. is_teacher() — check karta hai ke logged-in user ka role Teacher hai.
2. is_student_owner(UUID) — verify karta hai ke student record logged-in student ka apna hai.
3. is_teacher_of_class(UUID) — verify karta hai ke Teacher kisi specific class ko teach karta hai.
4. is_student_in_class(UUID) — verify karta hai ke Student kisi specific class mein enrolled hai.
5. is_teacher_of_enrollment(UUID) — enrollment ke through Teacher ki class assignment verify karta hai.
6. is_teacher_of_attendance(UUID) — attendance record ke through Teacher ki class assignment verify karta hai.
Security Configuration:
- Sab helper functions SECURITY DEFINER ke saath create kiye gaye hain.
- search_path empty set kiya gaya hai.
- Functions STABLE hain.
- Public execution revoke ki gayi hai.
- Authenticated users ko execute permission di gayi hai.
2. Legacy Table Security
- students_legacy par RLS enable karti hai.
- anon aur authenticated roles ki tamam table privileges revoke karti hai.
3. RLS Enablement

In tamam 11 tables par Row Level Security enable karti hai:
- profiles
- classes
- students
- enrollments
- student_id_counters
- attendance_sessions
- attendance
- leave_requests
- attendance_corrections
- student_reference_photos
- student_auth_otps
4. Profiles Policies — 2 Policies
- User sirf apna profile view kar sakta hai.
- User apne profile ko update kar sakta hai; table-level policy mein identity check hoti hai.
5. Classes Policies — 4 Policies
- Teacher sirf assigned classes view kar sakta hai.
- Student sirf apni enrolled classes view kar sakta hai.
- Teacher apni assigned class create kar sakta hai.
- Teacher apni assigned class update kar sakta hai.
6. Students Policies — 3 Policies
- Teacher student records view kar sakta hai.
- Student sirf apna record view kar sakta hai.
- Teacher student records update kar sakta hai.
- Direct student INSERT policy nahi banayi gayi; admission ke liye admit_student() intended hai.
7. Enrollments Policies — 3 Policies
- Teacher enrollments view kar sakta hai.
- Student sirf apni enrollments view kar sakta hai.
- Teacher enrollments update kar sakta hai.
- Direct enrollment INSERT policy nahi banayi gayi; admission function intended hai.
8. Student ID Counters Policies — 1 Policy
- Teacher ID counters view kar sakta hai.
- Direct INSERT, UPDATE aur DELETE policies create nahi ki gayin.
- Counters trusted database functions ke through access hone ke liye designed hain.
9. Attendance Sessions Policies — 4 Policies
- Teacher assigned class ke attendance sessions view kar sakta hai.
- Student apni class ke attendance sessions view kar sakta hai.
- Teacher assigned class ka attendance session create kar sakta hai.
- Teacher assigned class ka session update kar sakta hai.
- Session create karte waqt started_by logged-in user ki UUID honi chahiye.
10. Attendance Policies — 6 Policies
- Teacher assigned class ki attendance view kar sakta hai.
- Student apni attendance view kar sakta hai.
- Student apni selfie submit kar sakta hai, jab session open ho.
- Student submission mein status NULL, review status submitted, selfie path aur submission time required hain.
- Teacher assigned enrollment ki attendance create kar sakta hai.
- Teacher submitted attendance review/update kar sakta hai.
- Student rejected selfie dobara submit kar sakta hai.
11. Leave Requests Policies — 4 Policies
- Student apni leave requests view kar sakta hai.
- Teacher assigned enrollment ki leave requests view kar sakta hai.
- Student pending leave request submit kar sakta hai.
- Teacher pending request approve ya reject kar sakta hai.
- Review ke waqt teacher ki UUID aur review timestamp required hain.
12. Attendance Corrections Policies — 3 Policies
- Teacher assigned class ki correction history view kar sakta hai.
- Student apni correction history view kar sakta hai.
- Teacher assigned attendance ki correction create kar sakta hai.
- Correction records ke UPDATE aur DELETE policies create nahi ki gayin.
13. Reference Photo History Policies — 4 Policies
- Teacher reference photo history view kar sakta hai.
- Student apni reference photos view kar sakta hai.
- Teacher new reference photo add kar sakta hai.
- Teacher reference photo history update kar sakta hai.
14. Student Auth OTP Policies — 1 Policy
- Teacher student OTP ka metadata view kar sakta hai.
- OTP hash direct authenticated users ko expose nahi kiya jata.
- OTP creation aur updates trusted database functions ke liye reserved hain.
15. Table Permissions / Grants

Authenticated users ke liye table-level SQL permissions define karti hai:
- profiles: SELECT, UPDATE (full_name only).
- classes: SELECT, INSERT, UPDATE.
- students: SELECT, UPDATE.
- enrollments: SELECT, UPDATE.
- student_id_counters: SELECT.
- attendance_sessions: SELECT, INSERT, UPDATE.
- attendance: SELECT, INSERT, limited UPDATE.
- leave_requests: SELECT, INSERT, limited UPDATE.
- attendance_corrections: SELECT, INSERT.
- student_reference_photos: SELECT, INSERT, UPDATE.
- student_auth_otps: SELECT on selected metadata columns only.
16. Auth Signup Function — handle_new_user()
- Supabase Auth mein new user create hone par automatically profiles record insert karti hai.
- Auth UUID ko profile ID ke taur par use karti hai.
- Auth metadata se full_name leti hai.
- Name missing ya empty ho to New User use karti hai.
- Auth email profile mein save karti hai.
- Har naye user ka role automatically student set karti hai.
- Existing profile ID par duplicate insert nahi karti (ON CONFLICT DO NOTHING).
- Function SECURITY DEFINER hai.
- Public execution revoke ki gayi hai.
17. Auth Signup Trigger — on_auth_user_created
- Purana on_auth_user_created trigger drop karti hai, agar pehle se ho.
- auth.users table par AFTER INSERT trigger create karti hai.
- Har new Auth user ke liye handle_new_user() execute hota hai.
Final Output
11 tables secured with RLS
- 6 helper functions created.
- 11 tables par RLS enabled.
- 32 RLS policies created.
- Table-level permissions aur column-level restrictions configured.
- 1 Auth signup function created.
- 1 Auth signup trigger created.
- Legacy students table access restricted.
Important Architecture Notes
1. Default Student Role: Is migration ke mutabiq har new Auth user ka profiles.role automatically student set hota hai. Teacher account ke liye trusted process se role assign karna zaroori hai.
2. Teacher Access: Is migration mein kuch teacher policies is_teacher() ke through all students/enrollments/reference photos access allow karti hain. Ye initial policies hain; Migration 006 mein kuch access rules narrow kiye gaye hain.
3. Attendance: Teacher attendance review ke liye reviewed_by aur reviewed_at required hain.
4. OTP Security: Authenticated users ko OTP hash ka direct SELECT access nahi diya gaya.
5. Important Dependency: Is migration mein profiles table aur profiles.role par multiple functions aur policies depend karti hain.

File 4: 202611250004_setup_rls_policies.sql
A. File identification
- Folder path: supabase/migrations
- Filename: 202611250004_setup_rls_policies.sql
- Current migration/component: Migration 004 (RLS, helper functions, permissions & auth signup trigger)
B. Existing problem
- handle_new_user() har naye Auth user ko default 'student' role assign karti thi — jo "no default role" requirement ke khilaf hai.
- is_teacher() sirf profiles.role = 'teacher' dekhti thi, jabke teacher identity primary table public.teachers (t.user_id = auth.uid() AND t.is_active = true) se verify honi chahiye.
- is_teacher_of_class, is_teacher_of_enrollment, is_teacher_of_attendance aur "Teachers can create assigned classes" / "Teachers can update assigned classes" c.teacher_id = auth.uid() compare kar rahe thay, jabke c.teacher_id ab teachers.id hai.
C. Required changes
- handle_new_user() ko update karein taake naye Auth user ke liye profiles row banate waqt role NULL rahe (kisi bhi matched teacher/student record ke email se automatically link karke role set kare agar active primary record pehle se match ho, warna NULL rakhe — koi default 'student' ya 'teacher' na de).
- is_teacher() ko update karein taake active public.teachers record (t.user_id = auth.uid() AND t.is_active = TRUE) check ho.
- is_teacher_of_class, is_teacher_of_enrollment, is_teacher_of_attendance aur classes policies ko teachers.id ke zariye auth.uid() match karne ke liye update karein.
E. Change summary
- File changed: 202611250004_setup_rls_policies.sql
- Database objects changed: is_teacher(), is_student_owner(), is_teacher_of_class(), is_student_in_class(), is_teacher_of_enrollment(), is_teacher_of_attendance(), classes policies, and handle_new_user().
- Previous behavior: handle_new_user() hardcoded 'student' for every new user; teacher helpers matched teacher_id = auth.uid() directly.
- New behavior: No default role is ever assigned; teacher identity resolves through active public.teachers (user_id = auth.uid()) and classes.teacher_id (teachers.id).
- Dependent files/components: Migration 005, Migration 006, Migration 007.

-----------------------------------------------------------------------------------------------------------------------

Migration 005 — Business Logic Functions
File Name: 202611250005_business_logic_functions.sql

Purpose: MASS ke student admission, automatic Student ID generation, roll number allocation aur student activation OTP ke backend workflows implement karna.
Database Output / Functionality
1. Cryptographic Security Setup
- extensions schema create karti hai, agar pehle se available na ho.
- pgcrypto extension install karti hai, agar installed na ho.
- Required cryptographic functions verify karti hai:
  - gen_random_bytes()
  - crypt()
  - gen_salt()
- Required function missing ho to migration exception generate karti hai.
2. OTP Failed Attempts
- student_auth_otps table mein failed_attempts column add karti hai.
- Data type SMALLINT hai.
- Default value 0 hai.
- Existing NULL values ko 0 se update karti hai.
- Column ko NOT NULL banati hai.
- Constraint ke through failed attempts ki range 0–5 enforce karti hai.
3. Function: generate_student_id(TEXT, INTEGER)
- Permanent Student ID generate karti hai.
- Sirf Teacher ko use karne ki permission hai.
- Admission class exactly two digits honi chahiye.
- Enrollment year 1900–9999 ke darmiyan hona chahiye.
- student_id_counters table mein class aur year ke hisaab se sequence maintain karti hai.
- Atomic INSERT/UPDATE se next sequence allocate karti hai.
- Student ID ka format:
MASS-01-05-2026-001
- Function ki direct execution PUBLIC, anon aur authenticated users se revoke ki gayi hai.
- Ye internal database function ke taur par use hoti hai.
4. Function: generate_roll_number(UUID)
- Specific class ke liye automatic roll number generate karti hai.
- Sirf Teacher use kar sakta hai.
- Allocation ke waqt class row lock karti hai.
- Existing numeric roll numbers check karti hai.
- First available numeric roll number select karti hai.
- Minimum two digits ka format rakhti hai, example 01, 02, 10.
- 1, 01 aur 001 ko same numeric roll number samajhti hai.
- Direct execution PUBLIC, anon aur authenticated users se revoke hai.
5. Function: admit_student(...)
- New student admission ka complete database workflow execute karti hai.
- Sirf Teacher admission kar sakta hai.
- Verify karti hai ke class logged-in Teacher ko assigned hai.
- Class code aur academic year ka format validate karti hai.
- Academic year ka starting year Student ID mein use karti hai.
- Required student information validate karti hai.
- Date of birth aur admission date required hain.
- generate_student_id() se permanent Student ID generate karti hai.
- generate_roll_number() se automatic roll number generate karti hai, agar manual roll number provide na ho.
- Manual roll number bhi accept karti hai.
- Duplicate numeric roll numbers prevent karti hai, including 1, 01, 001.
- students table mein student record insert karti hai.
- enrollments table mein initial enrollment create karti hai.
- Result mein ye 4 values return karti hai:
  - Student UUID
  - Permanent Student ID
  - Enrollment UUID
  - Roll Number
- Authenticated users ko function execute karne ki permission hai; Teacher authorization function ke andar verify hoti hai.
6. Function: generate_student_activation_otp(UUID)
- Student activation ke liye four-digit OTP generate karti hai.
- Sirf Teacher use kar sakta hai.
- Verify karti hai ke student:
  - Active hai.
  - Supabase Auth account rakhta hai.
  - Current enrollment rakhta hai.
  - Logged-in Teacher ki assigned class mein enrolled hai.
- Cryptographically secure random bytes se OTP generate karti hai.
- OTP exactly four digits ka hota hai, example 0427.
- Previous unused activation OTPs invalidate karti hai.
- Database mein plain OTP ke bajaye bcrypt hash save karti hai.
- OTP expiry 10 minutes rakhti hai.
- OTP generate karne wale Teacher ki UUID save karti hai.
- Plain OTP authorized Teacher ko return karti hai.
- Authenticated users execute kar sakte hain, lekin Teacher authorization function ke andar verify hoti hai.
7. Function: verify_student_activation_otp(TEXT, TEXT)
- Permanent Student ID aur four-digit OTP verify karti hai.
- Student active hona chahiye aur Auth account linked hona chahiye.
- Latest valid activation OTP check karti hai.
- Expired, used ya five failed attempts wale OTP reject karti hai.
- OTP ko stored bcrypt hash ke against verify karti hai.
- Incorrect OTP par failed_attempts increment karti hai.
- Fifth failed attempt par OTP invalidate kar deti hai.
- Correct OTP par used_at timestamp save karti hai.
- Successful verification par student ka Auth User UUID return karti hai.
- Incorrect OTP par NULL return karti hai, taake failed-attempt update commit ho sake.
- Is function ko sirf service_role execute kar sakta hai.
- PUBLIC, anon aur authenticated users ki execution revoke hai.
Final Output
5 Business Logic Functions Created
Function	Main Responsibility
generate_student_id()	Permanent Student ID
generate_roll_number()	Automatic class roll number
admit_student()	Student admission + initial enrollment
generate_student_activation_otp()	Four-digit activation OTP
verify_student_activation_otp()	OTP verification + Auth UUID

Additional changes:
- pgcrypto extension configured.
- OTP failed-attempt tracking added.
- Five-attempt limit enforced.
- OTP expiry set to 10 minutes.
- OTP hashes stored instead of plain OTPs.
- Function-level execution permissions configured.
Important Architecture Notes
1. Student admission aur initial enrollment ek hi database function mein execute hote hain.
2. Student ID sequence class aur enrollment year ke basis par maintain hoti hai.
3. Manual roll number aur automatic roll number dono supported hain.
4. OTP verification function direct Flutter client ke liye accessible nahi; server-side service_role access required hai.
5. Important dependency: is_teacher() aur student account linking ke liye existing profiles aur students tables use hoti hain.
6. generate_student_activation_otp() ke liye student ka Auth account pehle se linked hona zaroori hai (students.user_id IS NOT NULL).

File 5: 202611250005_business_logic_functions.sql
A. File identification
- Folder path: supabase/migrations
- Filename: 202611250005_business_logic_functions.sql
- Current migration/component: Migration 005 (Business logic functions: admission & activation OTPs)
B. Existing problem
- admit_student(...) c.teacher_id = auth.uid() check kar raha tha, jabke c.teacher_id ab teachers.id hai.
- generate_student_activation_otp(UUID) aur verify_student_activation_otp(TEXT, TEXT) dono s.user_id IS NOT NULL require kar rahe thay — jis se CSV-imported ya unlinked student ka activation workflow ruk sakta tha jab s.user_id abhi NULL ho.
C. Required changes
- admit_student(...) mein logged-in teacher ka teachers.id resolve karein (t.user_id = auth.uid() AND t.is_active = TRUE) aur c.teacher_id = v_teacher_id verify karein.
- generate_student_activation_otp(UUID) mein c.teacher_id = v_teacher_id check karein aur active student ke liye OTP generate karein chahe s.user_id NULL ho ya linked.
- verify_student_activation_otp(TEXT, TEXT) mein OTP verify karke used_at mark karein aur s.user_id (jo NULL bhi ho sakta hai jab tak Auth account link na ho) return karein taake server-side Edge Function Auth account create/link kar sake.
E. Change summary
- File changed: 202611250005_business_logic_functions.sql
- Database objects changed: admit_student(), generate_student_activation_otp(), verify_student_activation_otp()
- Previous behavior: Teacher check compared c.teacher_id = auth.uid() and activation OTP functions required s.user_id IS NOT NULL.
- New behavior: Teacher check resolves public.teachers.id from auth.uid(); students can be admitted/imported with user_id = NULL and still receive/verify activation OTPs before Auth account linking.
- Dependent files/components: classes, students, enrollments, student_auth_otps, Edge Functions.

----------------------------------------------------------------------------------------------------------------------

Migration 006 — Subjects, Timetable & Security Hardening
File: supabase/migrations/202612030006_create_subjects_and_timetable.sql
1. Purpose
Is migration ka purpose MASS mein subject management, class-wise subject assignment, weekly timetable, Class Teacher synchronization aur subject-teacher access ka secure database structure banana hai.

Migration structure aur security rules create karti hai. Teacher assignments, class-subject links aur timetable rows automatically seed nahi karti; unke liye administrative setup function diya gaya hai.
2. Tables Created
A. subjects
- id — UUID primary key.
- subject_name — subject name, unique aur non-empty.
- teacher_id — profiles.id ka foreign key; nullable until teacher assignment.
- created_at — creation timestamp.
- Unique constraint: one teacher can be assigned to only one subject.
- Teacher assignment ke waqt profile ka role teacher hona required hai.
Migration six subjects insert karti hai:
1. English
2. Urdu
3. Mathematics
4. Science
5. Islamiat
6. Social Studies
B. class_subjects
- id — UUID primary key.
- class_id — classes.id foreign key.
- subject_id — subjects.id foreign key.
- created_at — creation timestamp.
- Unique constraint: same subject ek class mein duplicate assign nahi ho sakta.
C. timetable
- id — UUID primary key.
- class_id — classes.id foreign key.
- subject_id — subjects.id foreign key.
- day_of_week — Monday = 1, Saturday = 6.
- period_number — Period 1–6.
- start_time, end_time — period timings.
- created_at — creation timestamp.
- Composite foreign key ensures subject pehle us class ko assign ho.
- Unique constraints prevent duplicate class periods and duplicate subject periods across classes.
Approved timings:
Period	Time
P1	08:00–09:00
P2	09:00–10:00
P3	10:00–11:00
P4	11:00–12:00
P5	12:00–13:00
P6	13:00–14:00

Sunday timetable mein included nahi hai.
3. Functions and Triggers
Teacher validation and protection
- validate_mass_subject_teacher() — subject teacher assign karte waqt check karta hai ke profile ka role teacher ho.
- protect_mass_teacher_role() — assigned subject teacher ya Class Teacher ka role teacher se change hone se rokta hai.
- protect_mass_class_teacher() — timetable exist hone ke baad Class Teacher ko directly change hone se rokta hai.
Timetable validation
- mass_validate_timetable_completeness(UUID) — class ka timetable either empty ho sakta hai ya complete 36 entries ka hona chahiye.
- mass_validate_p1_consistency(UUID) — Monday–Saturday P1 mein same subject aur teacher required hain.
- mass_sync_class_teacher(UUID) — P1 subject teacher ko automatically classes.teacher_id mein set karta hai.
- mass_check_class_timetable(UUID) — validation aur synchronization ek saath perform karta hai; per-class advisory lock use karta hai.
- mass_timetable_deferred_check() — timetable INSERT, UPDATE aur DELETE ke baad deferred validation trigger chalata hai.
- mass_subject_deferred_check() — subject teacher change hone par affected classes ka timetable dobara validate aur Class Teacher sync karta hai.
Validation deferred constraint triggers ke through transaction COMMIT par hoti hai.
4. Authorization Helper Functions
- is_teacher_of_subject(UUID) — check karta hai ke logged-in teacher kisi subject ka assigned teacher hai.
- is_subject_teacher_of_class(UUID) — check karta hai ke teacher kisi class mein assigned subject parhata hai.
- is_student_of_subject(UUID) — check karta hai ke student ki class mein particular subject assigned hai.
- is_teacher_of_student(UUID) — check karta hai ke logged-in teacher student ka current Class Teacher hai.
Important: Migration 004 ka is_teacher_of_class() change nahi kiya gaya. Iska meaning ab bhi sirf Class Teacher hai, subject teacher nahi.
5. Subject Teacher Roster RPC
get_subject_class_roster(UUID)

Subject teacher ko assigned class ka limited roster return karta hai:
- Roll number
- Student name
- Class name
- Section
Is RPC se father name, DOB, gender, contact number, address, photos, OTP information ya internal student IDs return nahi hote.
6. RLS Policies and Access Control
Teen new tables par RLS enable ki gayi:
- subjects
- class_subjects
- timetable
Access rules:
- Class Teacher — apni class ke complete student profiles, enrollments, reference photos aur OTP metadata access kar sakta hai.
- Subject Teacher — apni assigned subjects/classes ka relevant timetable aur class information dekh sakta hai. Limited student roster ke liye RPC use hota hai.
- Student — apni class ke subjects, class-subject links aur timetable dekh sakta hai.
- Daily attendance policies aur attendance model Migration 004 ke mutabiq hi rakhe gaye hain.
Migration 004 ki broad teacher policies drop ki gayi hain, taake har teacher ko automatically tamam students ka access na mile.
7. Table Permissions and Function Permissions
- New tables par authenticated users ko sirf SELECT permission di gayi hai.
- anon aur authenticated ke unnecessary table privileges revoke kiye gaye.
- Authenticated users ko DELETE, TRUNCATE, TRIGGER aur REFERENCES privileges nahi diye gaye.
- Existing tables ke grants reset karke limited permissions restore ki gayi hain.
- Student identity fields app se update nahi ho sakte.
- Enrollment mein sirf roll_number aur is_current update ho sakte hain.
- OTP hash aur failed-attempt information authenticated users ke liye inaccessible rakhi gayi.
- Internal validation/trigger functions API users ke liye inaccessible hain.
- Authorization helpers aur roster RPC sirf authenticated users execute kar sakte hain.
8. Administrative Setup Functions
Ye functions real database records se IDs resolve karte hain; fake UUIDs create nahi karte.
Function	Purpose
mass_resolve_setup_classes(TEXT)	Academic year ke actual Class 01–06 records find karta hai
mass_setup_subject_teachers()	Six approved teachers ko six subjects assign karta hai
mass_setup_class_subjects(TEXT)	Har class ko six subjects assign karta hai
mass_setup_weekly_timetable(TEXT)	216 weekly timetable entries create karta hai
mass_setup_school_timetable(TEXT)	Upar ke tamam setup steps ek call mein execute karta hai

Setup function service_role ko execute permission ke saath diya gaya hai. Setup ke liye real teacher profiles aur six class records pehle se database mein hone chahiye.

Expected setup:
- 6 subject teachers
- 36 class-subject assignments
- 216 timetable entries
- 6 classes × 6 days × 6 periods
Setup existing timetable rows ko overwrite nahi karta.
9. Migration Self-Check
Migration ke end par automatic security checks hain. Ye verify karte hain:
- Six subjects exist karte hain.
- New tables par RLS enabled hai.
- anon ke paas unauthorized table access nahi.
- authenticated ke paas DELETE/TRUNCATE aur excess privileges nahi.
- New tables par authenticated users write nahi kar sakte.
- Private student tables par broad is_teacher() policies baqi nahi.
- Restricted functions ki execution permissions sahi hain.
Kisi required check ke fail hone par migration transaction rollback ho sakti hai.
10. Final Output
Migration 006 MASS ke liye subjects, class-subject assignments, weekly timetable, Class Teacher synchronization aur subject-teacher access ka database foundation create karti hai.

Important architecture notes:
- Har subject ka ek assigned teacher hai.
- Timetable mein separate teacher_id column nahi; teacher subjects.teacher_id se derive hota hai.
- P1 teacher automatically Class Teacher banta hai.
- Timetable complete hone ke liye har class mein 36 entries required hain.
- Subject teachers aur Class Teachers ke permissions alag rakhe gaye hain.
- Migration timetable rows aur teacher assignments seed nahi karti; administrative setup baad mein run karna hota hai.

File 6: 202612030006_create_subjects_and_timetable.sql
A. File identification
- Folder path: supabase/migrations
- Filename: 202612030006_create_subjects_and_timetable.sql
- Current migration/component: Migration 006 (Subjects, class subjects, weekly timetable, Class Teacher sync & RLS)
B. Existing problem
- subjects.teacher_id profiles(id) ko reference kar raha tha — ab isay primary table public.teachers(id) ko reference karna chahiye.
- validate_mass_subject_teacher(), protect_mass_teacher_role(), mass_validate_p1_consistency(), mass_sync_class_teacher(), is_teacher_of_subject(), is_subject_teacher_of_class(), is_teacher_of_student(), aur mass_setup_subject_teachers() sab profiles aur auth.uid() ko teacher ID ke taur par treat kar rahe thay, jabke ab teachers.id primary teacher key hai.
C. Required changes
- subjects.teacher_id ka foreign key REFERENCES public.teachers(id) ON DELETE RESTRICT set karein.
- Subject teacher validation, role protection, P1 consistency, Class Teacher sync, teacher authorization helpers, aur mass_setup_subject_teachers() ko public.teachers (id aur user_id) ke mutabiq update karein.
E. Change summary
- File changed: 202612030006_create_subjects_and_timetable.sql
- Database objects changed: subjects.teacher_id FK, validate_mass_subject_teacher(), protect_mass_teacher_role(), is_teacher_of_subject(), is_subject_teacher_of_class(), is_teacher_of_student(), mass_setup_subject_teachers().
- Previous behavior: Teacher assignments and checks used profiles.id and auth.uid() directly.
- New behavior: Teacher assignments and checks use primary public.teachers.id and resolve auth.uid() via teachers.user_id.
- Dependent files/components: subjects, classes, timetable, Migration 007.

-----------------------------------------------------------------------------------------------------------------------

Migration 007 — Teachers Primary Table & Profile Synchronization
File: supabase/migrations/202612040007_create_teachers_table.sql
1. Purpose
Is migration ka purpose teachers ke liye separate teachers table create karna hai, jahan teacher ki primary information store hogi.

Saath hi, teacher ka name, email aur role existing profiles table mein automatically synchronize hotay hain, taake existing application/database relationships compatible rahen.
2. Table Created: teachers
Teacher-specific information store karne ke liye new table create hoti hai.
Column	Description
id	UUID primary key
user_id	profiles.id ka unique foreign key
teacher_name	Teacher ka full name
email	Teacher email
role	Default teacher
phone_number	Phone number
date_of_birth	Date of birth
gender	Gender
qualification	Educational qualification
specialization	Subject/specialization
joining_date	Joining date
employment_type	Employment type
home_address	Residential address
emergency_contact_name	Emergency contact person
emergency_contact_number	Emergency contact number
is_active	Account active status, default TRUE
created_at	Creation timestamp

Relationships:
- user_id references profiles(id).
- user_id is UNIQUE, meaning one profile can be linked to only one teacher record.
- Profile delete hone par linked teacher record bhi delete hota hai (ON DELETE CASCADE).
3. Validation Constraints
- teacher_name empty nahi ho sakta.
- email empty nahi ho sakta.
- role sirf teacher ho sakta hai.
- gender allowed values: male, female, other, ya NULL.
- employment_type allowed values: permanent, contract, visiting, ya NULL.
- Email ke liye case-insensitive unique index create hota hai, taake duplicate emails different letter casing ke saath insert na hon.
4. Row Level Security
teachers table par RLS enable ki gayi hai