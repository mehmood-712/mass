UI Theme Demo Sequence (ui_test_app)

Mentor ko UI theme demo karne ke liye lib/ folder mein files ko neechay diye gaye sequence aur structure mein organize karein:

Folder Structure

ui_test_app/
└── lib/
    ├── main.dart
    ├── theme/
    │   └── app_theme.dart
    ├── widgets/
    │   └── common_widgets.dart
    ├── data/
    │   └── mock_attendance_data.dart
    └── screens/
        ├── demo_menu_screen.dart
        ├── login_screen.dart
        ├── teacher_dashboard_screen.dart
        ├── mark_attendance_screen.dart
        ├── attendance_records_screen.dart
        ├── student_dashboard_screen.dart
        └── leave_request_screen.dart


Step-by-Step Sequence

1. Folders Ka Sequence (lib/ Ke Andar)
MASS (ui_test_app) ke lib/ folder ko in hisson mein baantein taake har cheez apni jagah ho:

lib/main.dart — App yahin se start hoti hai.

lib/theme/ — Sirf colors, fonts, aur button/card styles.

lib/data/ — Dummy (demo) data jaise students ke naam, classes, aur attendance records.

lib/widgets/ — Chhote reusable UI parts (cards, badges, popups) jo baar-baar kaam aayein.

lib/screens/ — App ke poore pages (Login, Dashboards, Mark Attendance, Records, Leave).

2. File Import Sequence 
app_theme.dart (lib/theme/): Blue aur status colors set karti hai. Import: main.dart, common_widgets.dart, aur sab screens mein (same look ke liye).

mock_attendance_data.dart (lib/data/): Fake demo data rakhti hai. Import: teacher_dashboard_screen.dart, mark_attendance_screen.dart, attendance_records_screen.dart, student_dashboard_screen.dart, aur leave_request_screen.dart mein (dummy data dikhane ke liye).

common_widgets.dart (lib/widgets/): Cards, badges, search box, aur popups banati hai. Import: sab screens mein (code repeat na ho).

login_screen.dart (lib/screens/): Login, error, aur role select dikhati hai. Import: demo_menu_screen.dart aur dashboards mein.

teacher_dashboard_screen.dart (lib/screens/): Teacher stats, recent records, aur buttons dikhati hai. Import: login_screen.dart, mark_attendance_screen.dart, attendance_records_screen.dart, aur demo_menu_screen.dart mein.

mark_attendance_screen.dart (lib/screens/): Class, search, attendance mark, submit popup, aur save/offline status dikhati hai. Import: teacher_dashboard_screen.dart aur demo_menu_screen.dart mein.

attendance_records_screen.dart (lib/screens/): Date history, percentage/status, aur PDF UI dikhati hai. Import: teacher_dashboard_screen.dart, student_dashboard_screen.dart, aur demo_menu_screen.dart mein.

student_dashboard_screen.dart (lib/screens/): Student percentage, history/calendar, PDF, aur leave option dikhati hai. Import: login_screen.dart, attendance_records_screen.dart, leave_request_screen.dart, aur demo_menu_screen.dart mein.

leave_request_screen.dart (lib/screens/): Leave balance, apply form, aur leave status cards dikhati hai. Import: student_dashboard_screen.dart aur demo_menu_screen.dart mein.

demo_menu_screen.dart (lib/screens/): Demo ke liye sab screens ke buttons ka menu hai. Import: main.dart aur screens mein (jaldi wapsi ke liye).

main.dart (lib/): App start karta, theme lagata, aur pehli screen kholta hai. Import: kisi file mein nahi.

3. Kis Order Mein Banayein Aur Import Karein (Aasan Tarika)
Neeche se upar is order mein chalein taake kisi file ko aisi cheez import na karni pare jo abhi bani hi na ho:

app_theme.dart banayein (is mein apni kisi file ka import nahi hoga).

mock_attendance_data.dart banayein (is mein bhi kisi screen ya widget ka import nahi hoga).

common_widgets.dart banayein aur sirf app_theme.dart import karein.

Feature screens (login_screen.dart, teacher_dashboard_screen.dart, mark_attendance_screen.dart, attendance_records_screen.dart, student_dashboard_screen.dart, leave_request_screen.dart) banayein aur in mein app_theme.dart, common_widgets.dart, mock_attendance_data.dart, aur aglipichli connected screen import karein.

demo_menu_screen.dart banayein aur is mein theme, widgets, aur sab screens import karein.

Aakhir mein main.dart mein app_theme.dart aur demo_menu_screen.dart (ya login_screen.dart) import karein.

4. Images Ki 5 Main Khamiyaan Jo UI Mein Theek Karni Hain
Colors mix hain: Uploaded pics mein green, teal, orange, aur purple themes hain. MASS ke UI mein sirf Imperial Blue (#002366) aur Midnight Royal Blue (#0A1D56) rakhein.

Color theory ka use zaroor karein: Sirf blue shades rakhne se UI flat ya monotonous lag sakta hai; is liye color theory ke mutabiq primary blue ke saath neutral backgrounds (off-white/light grey/dark text) aur semantic status accents (Present/On-time, Absent, Leave, On-Duty, Late) ka balanced contrast rakhein taake UI versatile aur eye-catching ho.

Extra roles aur self check-in hain: Kuch pics mein Company/Employee/Map ya khud check-in/out dikhaya gaya hai, jabke MASS mein sirf Teacher aur Student ke flows hain.

Error aur offline popups alag-alag hain: Login error, save fail, aur offline/online save wale states ko clear popups/messages ke tor par shamil karein.

Mobile screen par tables tang lagti hain: Bari tables aur charts ke bajaye mobile par cards, date strip, aur popups/sheets use karein.
