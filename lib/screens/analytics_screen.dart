import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/progress_service.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Progress'),
        backgroundColor: const Color(0xFF1A1A2E),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Performance Overview', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 20),
            _statCard('🧮 Aptitude', progress.aptitudeScore, progress.aptitudeAttempted, const Color(0xFF6C63FF)),
            const SizedBox(height: 14),
            _statCard('💻 Technical', progress.technicalScore, progress.technicalAttempted, const Color(0xFF00BCD4)),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: _activityCard('📄 Resumes Built', progress.resumesBuilt, const Color(0xFF4CAF50))),
                const SizedBox(width: 14),
                Expanded(child: _activityCard('🎯 Interviews Practiced', progress.interviewPracticed, const Color(0xFFFF9800))),
              ],
            ),
            const SizedBox(height: 28),
            if (progress.aptitudeAttempted > 0 || progress.technicalAttempted > 0) ...[
              const Text('Score Distribution', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 16),
              Container(
                height: 220,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: 100,
                    barGroups: [
                      if (progress.aptitudeAttempted > 0)
                        BarChartGroupData(x: 0, barRods: [
                          BarChartRodData(
                            toY: (progress.aptitudePercent * 100),
                            color: const Color(0xFF6C63FF),
                            width: 40,
                            borderRadius: BorderRadius.circular(6),
                          )
                        ]),
                      if (progress.technicalAttempted > 0)
                        BarChartGroupData(x: 1, barRods: [
                          BarChartRodData(
                            toY: (progress.technicalPercent * 100),
                            color: const Color(0xFF00BCD4),
                            width: 40,
                            borderRadius: BorderRadius.circular(6),
                          )
                        ]),
                    ],
                    titlesData: FlTitlesData(
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (val, _) {
                            switch (val.toInt()) {
                              case 0: return const Text('Aptitude', style: TextStyle(color: Colors.white70, fontSize: 11));
                              case 1: return const Text('Technical', style: TextStyle(color: Colors.white70, fontSize: 11));
                              default: return const SizedBox();
                            }
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (val, _) => Text(
                            '${val.toInt()}%',
                            style: const TextStyle(color: Colors.white38, fontSize: 10),
                          ),
                          reservedSize: 36,
                        ),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: FlGridData(
                      getDrawingHorizontalLine: (_) => const FlLine(color: Colors.white10, strokeWidth: 1),
                    ),
                    borderData: FlBorderData(show: false),
                  ),
                ),
              ),
            ] else
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: Column(
                    children: [
                      Text('📊', style: TextStyle(fontSize: 40)),
                      SizedBox(height: 12),
                      Text('No data yet. Start practicing!',
                          style: TextStyle(color: Colors.white54, fontSize: 15)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String title, int score, int attempted, Color color) {
    final percent = attempted == 0 ? 0 : (score / attempted * 100).round();
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
              Text('$percent%', style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: attempted == 0 ? 0 : score / attempted,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Text('$score correct out of $attempted questions',
              style: const TextStyle(color: Colors.white54, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _activityCard(String title, int count, Color color) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$count', style: TextStyle(color: color, fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}