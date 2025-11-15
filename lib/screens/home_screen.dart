// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/activities_provider.dart';
import '../widgets/activity_card.dart';
import 'add_edit_activity_screen.dart';
import 'activity_details_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future _load() async {
    await Provider.of<ActivitiesProvider>(context, listen: false).loadActivities();
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ActivitiesProvider>(context);

    final totalCalories = provider.totalCalories();
    final totalMinutes = provider.totalMinutes();
    final totalWorkouts = provider.activities.length;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // ---------------- HEADER ---------------------
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              "Hi, Gayathri 👋",
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "Let's check your activity",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),

                        CircleAvatar(
                          radius: 26,
                          backgroundColor: Colors.purple,
                          child: const Icon(Icons.person, color: Colors.white, size: 28),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ---------------- SUMMARY CARDS ---------------------
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(child: _summaryCard(Icons.fitness_center, "Workouts", totalWorkouts.toString(), Colors.purple)),
                        const SizedBox(width: 10),
                        Expanded(child: _summaryCard(Icons.timer, "Minutes", "$totalMinutes min", Colors.blue)),
                        const SizedBox(width: 10),
                        Expanded(child: _summaryCard(Icons.local_fire_department, "Calories", "$totalCalories kcal", Colors.orange)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ---------------- MINI WEEKLY CHART ---------------------
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                          height: 160,
                          child: Builder(
                            builder: (context) {
                              final weekly = provider.weeklyCalories();
                              final labels = weekly.keys.toList();
                              final values = weekly.values.map((e) => e.toDouble()).toList();

                              final maxVal = values.isEmpty
                                  ? 10.0
                                  : values.reduce((a, b) => a > b ? a : b);

                              return BarChart(
                                BarChartData(
                                  alignment: BarChartAlignment.spaceAround,
                                  maxY: maxVal < 10 ? 10 : maxVal * 1.2,
                                  barTouchData: BarTouchData(enabled: false),
                                  titlesData: FlTitlesData(
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        getTitlesWidget: (value, meta) {
                                          final idx = value.toInt();
                                          if (idx < 0 || idx >= labels.length) {
                                            return const SizedBox.shrink();
                                          }
                                          return Text(labels[idx].toString(), style: const TextStyle(fontSize: 11));

                                        },
                                        interval: 1,
                                        reservedSize: 20,
                                      ),
                                    ),
                                    leftTitles: AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    rightTitles: AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    topTitles: AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                  ),
                                  borderData: FlBorderData(show: false),
                                  gridData: FlGridData(show: false),
                                  barGroups: List.generate(
                                    values.length,
                                    (i) => BarChartGroupData(
                                      x: i,
                                      barRods: [
                                        BarChartRodData(
                                          toY: values[i],
                                          width: 14,
                                          borderRadius: BorderRadius.circular(4),
                                          color: Colors.purple,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ---------------- DISCOVER WORKOUTS ---------------------
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: const [
                        Text(
                          "Discover Workouts",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(child: _discoverCard("Cardio", "10 Exercises", Colors.redAccent.withOpacity(0.15))),
                        const SizedBox(width: 12),
                        Expanded(child: _discoverCard("Yoga", "8 Exercises", Colors.greenAccent.withOpacity(0.15))),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // ---------------- ACTIVITY LIST ---------------------
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () => provider.loadActivities(),
                      child: provider.activities.isEmpty
                          ? const Center(child: Text("No activities yet"))
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              itemCount: provider.activities.length,
                              itemBuilder: (context, i) {
                                final a = provider.activities[i];
                                return ActivityCard(
                                  activity: a,
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ActivityDetailsScreen(activity: a),
                                    ),
                                  ),
                                  onDelete: () async {
                                    final confirmed = await showDialog<bool>(
                                      context: context,
                                      builder: (_) => AlertDialog(
                                        title: const Text('Delete'),
                                        content: const Text('Delete this activity?'),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                                          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
                                        ],
                                      ),
                                    );
                                    if (confirmed == true) {
                                      await provider.deleteActivity(a.id!);
                                    }
                                  },
                                );
                              },
                            ),
                    ),
                  ),
                ],
              ),
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.purple,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditActivityScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  // SUMMARY CARD WIDGET
  Widget _summaryCard(IconData icon, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: color,
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        ],
      ),
    );
  }

  // DISCOVER CARD WIDGET
  static Widget _discoverCard(String title, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
