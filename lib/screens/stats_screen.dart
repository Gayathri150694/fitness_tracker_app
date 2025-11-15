// lib/screens/stats_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/activities_provider.dart';
import 'package:fl_chart/fl_chart.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  // WEEKDAY LABELS FOR fl_chart
  String _weekdayLabel(int index) {
    switch (index) {
      case 1:
        return "Mon";
      case 2:
        return "Tue";
      case 3:
        return "Wed";
      case 4:
        return "Thu";
      case 5:
        return "Fri";
      case 6:
        return "Sat";
      case 0:
      default:
        return "Sun";
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ActivitiesProvider>(context);
    final weekly = provider.weeklyCalories(); // Map<int,int>

    final labels = weekly.keys.toList();  // 0..6
    final values = weekly.values.toList().map((e) => e.toDouble()).toList();

    final maxVal = (values.isEmpty ? 10.0 : values.reduce((a, b) => a > b ? a : b));

    return Scaffold(
      appBar: AppBar(title: const Text('Weekly Stats')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // ---------------------- WEEKLY BAR CHART CARD ----------------------
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Calories (last 7 days)',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 220,
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: (maxVal < 10 ? 10 : maxVal * 1.2),
                          barTouchData: BarTouchData(enabled: true),
                          titlesData: FlTitlesData(
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 1,
                                getTitlesWidget: (value, meta) {
                                  final idx = value.toInt();
                                  if (!labels.contains(idx)) return const SizedBox.shrink();
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      _weekdayLabel(idx),
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                  );
                                },
                                reservedSize: 32,
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: (maxVal / 4 == 0 ? 5 : maxVal / 4),
                                reservedSize: 40,
                              ),
                            ),
                            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          gridData: FlGridData(show: true, horizontalInterval: maxVal / 4),
                          borderData: FlBorderData(show: false),
                          barGroups: List.generate(values.length, (i) {
                            return BarChartGroupData(
                              x: labels[i],
                              barRods: [
                                BarChartRodData(
                                  toY: values[i],
                                  width: 18,
                                  borderRadius: BorderRadius.circular(6),
                                  color: Colors.deepPurple,
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ---------------------- TOTAL CALORIES CARD ----------------------
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: const Icon(Icons.local_fire_department, color: Colors.orange),
                title: const Text(
                  'Total Calories',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: Text(
                  '${provider.totalCalories()} kcal',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ---------------------- TOTAL MINUTES CARD ----------------------
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
                leading: const Icon(Icons.timer, color: Colors.blue),
                title: const Text(
                  'Total Minutes',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: Text(
                  '${provider.totalMinutes()} mins',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
