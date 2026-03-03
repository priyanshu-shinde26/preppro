import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import '../services/ai_service.dart';
import '../services/progress_service.dart';

class InterviewScreen extends StatefulWidget {
  const InterviewScreen({super.key});

  @override
  State<InterviewScreen> createState() => _InterviewScreenState();
}

class _InterviewScreenState extends State<InterviewScreen> {
  final List<Map<String, String>> roles = [
    {'role': 'Software Engineer', 'icon': '💻'},
    {'role': 'Data Analyst', 'icon': '📊'},
    {'role': 'Web Developer', 'icon': '🌐'},
    {'role': 'Android Developer', 'icon': '📱'},
    {'role': 'AI/ML Engineer', 'icon': '🤖'},
    {'role': 'Business Analyst', 'icon': '📋'},
  ];

  final List<String> types = ['HR', 'Technical', 'Behavioral', 'Mixed'];
  String selectedRole = 'Software Engineer';
  String selectedType = 'Mixed';
  String questions = '';
  bool loading = false;

  Future<void> generate() async {
    setState(() { loading = true; questions = ''; });
    final result = await AIService.generateInterviewQuestions(selectedRole, selectedType);
    setState(() { questions = result; loading = false; });
    context.read<ProgressService>().incrementInterview();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Interview Prep'),
        backgroundColor: const Color(0xFF1A1A2E),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Role', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: roles.map((r) {
                final selected = selectedRole == r['role'];
                return GestureDetector(
                  onTap: () => setState(() => selectedRole = r['role']!),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFFFF9800).withOpacity(0.3) : const Color(0xFF1A1A2E),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: selected ? const Color(0xFFFF9800) : Colors.white12),
                    ),
                    child: Text('${r['icon']} ${r['role']}',
                        style: const TextStyle(color: Colors.white, fontSize: 13)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            const Text('Interview Type', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 12),
            Row(
              children: types.map((t) {
                final selected = selectedType == t;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => selectedType = t),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? const Color(0xFFFF9800) : const Color(0xFF1A1A2E),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : generate,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF9800)),
                child: loading
                    ? const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                    SizedBox(width: 10),
                    Text('Generating Questions...'),
                  ],
                )
                    : const Text('🎯 Generate Interview Questions', style: TextStyle(fontSize: 16)),
              ),
            ),
            if (questions.isNotEmpty) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: MarkdownBody(
                  data: questions,
                  styleSheet: MarkdownStyleSheet(
                    p: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.7),
                    strong: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    h2: const TextStyle(color: Color(0xFFFF9800), fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}