📱 Fitness Tracker App

A modern and user-friendly Flutter fitness tracking application that allows users to record workouts, track calories, view weekly charts, and monitor progress — all stored locally using SQLite.
Developed as part of my CodeAlpha App Development Internship.

🚀 Features
📝 Activity Management
Add new workout activities
Edit existing activities
Delete activities
All data is stored locally (offline support)

📊 Analytics & Charts
Weekly calories burned chart using fl_chart
Mini bar chart dashboard on the Home screen
Detailed stats page with full bar graph
Dynamic weekly summary generated from activity history

🎨 User Interface
Clean and modern UI layout
Greeting header with avatar
Summary cards (Workouts, Minutes, Calories)
Discover workout categories
Smooth, responsive design for all screen sizes

🛠️ Tech Stack
Component	Technology
Framework	Flutter (Dart)
State Management	Provider
Local Database	SQLite (sqflite package)
Charts	fl_chart
Formatting	intl
Architecture	MVVM + Provider

lib/
 ├── db/
 │    └── app_database.dart
 ├── models/
 │    └── activity.dart
 ├── providers/
 │    └── activities_provider.dart
 ├── screens/
 │    ├── home_screen.dart
 │    ├── stats_screen.dart
 │    ├── add_edit_activity_screen.dart
 │    ├── activity_details_screen.dart
 ├── widgets/
 │    └── activity_card.dart
 └── main.dart

🎯 Learning Outcomes
Through this project, I gained practical experience in:
Building full Flutter applications
Managing state with Provider
Local database integration with SQLite
UI/UX design for mobile apps
Implementing charts and statistics
Optimizing navigation and screen structure

🙌 Acknowledgement
Special thanks to CodeAlpha for providing an opportunity to develop this project as part of the internship.

git clone https://github.com/Gayathri150694/fitness_tracker_app.git
🌐 GitHub: Gayathri150694
