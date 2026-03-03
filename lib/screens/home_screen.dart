import 'package:flutter/material.dart';
import '../widgets/feature_card.dart';
import 'aptitude_quiz_screen.dart';
import 'technical_mcq_screen.dart';
import 'resume_builder_screen.dart';
import 'interview_screen.dart';
import 'company_prep_screen.dart';
import 'analytics_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final features = [
      {
        'title': 'Aptitude Quiz',
        'subtitle': 'Timer-based AI questions',
        'icon': Icons.calculate,
        'color': const Color(0xFF6C63FF),
        'screen': const AptitudeQuizScreen(),
      },
      {
        'title': 'Technical MCQs',
        'subtitle': 'Java / Python / DBMS',
        'icon': Icons.code,
        'color': const Color(0xFF00BCD4),
        'screen': const TechnicalMCQScreen(),
      },
      {
        'title': 'Resume Builder',
        'subtitle': 'AI-powered resume',
        'icon': Icons.description,
        'color': const Color(0xFF4CAF50),
        'screen': const ResumeBuilderScreen(),
      },
      {
        'title': 'Interview Prep',
        'subtitle': 'HR & Technical Q&A',
        'icon': Icons.record_voice_over,
        'color': const Color(0xFFFF9800),
        'screen': const InterviewScreen(),
      },
      {
        'title': 'Company Prep',
        'subtitle': 'TCS, Infosys, Google...',
        'icon': Icons.business,
        'color': const Color(0xFFE91E63),
        'screen': const CompanyPrepScreen(),
      },
      {
        'title': 'My Progress',
        'subtitle': 'Analytics & scores',
        'icon': Icons.bar_chart,
        'color': const Color(0xFF9C27B0),
        'screen': const AnalyticsScreen(),
      },
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C63FF).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.school,
                        color: Color(0xFF6C63FF), size: 28),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Campus Prep AI',
                          style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      Text('Your placement partner 🚀',
                          style: TextStyle(
                              color: Colors.white54, fontSize: 13)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const Text('What do you want to practice?',
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      fontWeight: FontWeight.w500)),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: features.length,
                  itemBuilder: (context, index) {
                    final f = features[index];
                    return FeatureCard(
                      title: f['title'] as String,
                      subtitle: f['subtitle'] as String,
                      icon: f['icon'] as IconData,
                      color: f['color'] as Color,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => f['screen'] as Widget),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}