import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../services/ai_service.dart';

class CompanyPrepScreen extends StatefulWidget {
  const CompanyPrepScreen({super.key});

  @override
  State<CompanyPrepScreen> createState() => _CompanyPrepScreenState();
}

class _CompanyPrepScreenState extends State<CompanyPrepScreen> {
  final List<Map<String, dynamic>> companies = [
    {'name': 'TCS', 'color': const Color(0xFF0052CC)},
    {'name': 'Infosys', 'color': const Color(0xFF007CC3)},
    {'name': 'Wipro', 'color': const Color(0xFF341F6E)},
    {'name': 'Accenture', 'color': const Color(0xFFA100FF)},
    {'name': 'Cognizant', 'color': const Color(0xFF0033A0)},
    {'name': 'Google', 'color': const Color(0xFF4285F4)},
    {'name': 'Amazon', 'color': const Color(0xFFFF9900)},
    {'name': 'Microsoft', 'color': const Color(0xFF00A4EF)},
    {'name': 'Capgemini', 'color': const Color(0xFF0070AD)},
    {'name': 'HCL', 'color': const Color(0xFF005DAA)},
  ];

  String selectedCompany = '';
  String prepContent = '';
  bool loading = false;
  final _customCtrl = TextEditingController();

  Future<void> loadCompanyPrep(String company) async {
    setState(() { loading = true; prepContent = ''; selectedCompany = company; });
    final result = await AIService.generateCompanyPrep(company);
    setState(() { prepContent = result; loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Company Preparation'),
        backgroundColor: const Color(0xFF1A1A2E),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select a Company', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 2.5,
              ),
              itemCount: companies.length,
              itemBuilder: (_, i) {
                final c = companies[i];
                final isSelected = selectedCompany == c['name'];
                return GestureDetector(
                  onTap: () => loadCompanyPrep(c['name']),
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? (c['color'] as Color) : const Color(0xFF1A1A2E),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: isSelected ? (c['color'] as Color) : Colors.white12),
                    ),
                    alignment: Alignment.center,
                    child: Text(c['name'],
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _customCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Other company name...',
                      hintStyle: const TextStyle(color: Colors.white38),
                      filled: true,
                      fillColor: const Color(0xFF1A1A2E),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Colors.white12),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Colors.white12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    if (_customCtrl.text.isNotEmpty) {
                      loadCompanyPrep(_customCtrl.text.trim());
                    }
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE91E63)),
                  child: const Text('Go'),
                ),
              ],
            ),
            if (loading) ...[
              const SizedBox(height: 30),
              Center(
                child: Column(
                  children: [
                    const CircularProgressIndicator(color: Color(0xFFE91E63)),
                    const SizedBox(height: 12),
                    Text('Preparing $selectedCompany guide...', style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
            ],
            if (prepContent.isNotEmpty) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: MarkdownBody(
                  data: prepContent,
                  styleSheet: MarkdownStyleSheet(
                    p: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.7),
                    h1: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                    h2: const TextStyle(color: Color(0xFFE91E63), fontSize: 16, fontWeight: FontWeight.bold),
                    h3: const TextStyle(color: Colors.orangeAccent, fontSize: 15, fontWeight: FontWeight.bold),
                    strong: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    listBullet: const TextStyle(color: Colors.white54),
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