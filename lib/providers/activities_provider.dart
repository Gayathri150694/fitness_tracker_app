// lib/providers/activities_provider.dart
import 'package:flutter/material.dart';
import '../db/app_database.dart';
import '../models/activity.dart';
import 'package:intl/intl.dart';

class ActivitiesProvider with ChangeNotifier {
  final AppDatabase _db = AppDatabase();
  List<Activity> _activities = [];

  List<Activity> get activities => _activities;

  Future loadActivities() async {
    _activities = await _db.getAllActivities();
    notifyListeners();
  }

  Future addActivity(Activity a) async {
    await _db.insertActivity(a);
    await loadActivities();
  }

  Future updateActivity(Activity a) async {
    await _db.updateActivity(a);
    await loadActivities();
  }

  Future deleteActivity(int id) async {
    await _db.deleteActivity(id);
    await loadActivities();
  }

  // -------------------------------------------------------------
  // FIXED + OPTIMIZED — Weekly Calories Calculation for fl_chart
  // -------------------------------------------------------------
  //
  // Returns:
  // {0:Sun, 1:Mon, 2:Tue, 3:Wed, 4:Thu, 5:Fri, 6:Sat}
  //
  Map<int, int> weeklyCalories() {
    Map<int, int> weekly = {
      0: 0, // Sun
      1: 0, // Mon
      2: 0, // Tue
      3: 0, // Wed
      4: 0, // Thu
      5: 0, // Fri
      6: 0, // Sat
    };

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (final activity in _activities) {
      final date = DateTime(activity.date.year, activity.date.month, activity.date.day);
      final diff = today.difference(date).inDays; // 0 = today, 6 = 7 days ago

      if (diff >= 0 && diff <= 6) {
        // convert weekday → fl_chart index
        int weekday = activity.date.weekday; // Mon=1 ... Sun=7
        int flIndex = (weekday == 7) ? 0 : weekday; // Sunday → 0

        weekly[flIndex] = (weekly[flIndex] ?? 0) + activity.calories;
      }
    }

    return weekly;
  }

  // Total calories across all activities
  int totalCalories() => _activities.fold(0, (sum, a) => sum + a.calories);

  // Total minutes across all activities
  int totalMinutes() => _activities.fold(0, (sum, a) => sum + a.duration);
}
