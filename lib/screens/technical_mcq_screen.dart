import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/question_model.dart';
import '../services/ai_service.dart';
import '../services/progress_service.dart';
import '../widgets/timer_widget.dart';

class TechnicalMCQScreen extends StatefulWidget {
  const TechnicalMCQScreen({super.key});

  @override
  State<TechnicalMCQScreen> createState() => _TechnicalMCQScreenState();
}

class _TechnicalMCQScreenState extends State<TechnicalMCQScreen> {
  final Map<String, List<String>> subjectTopics = {
    'Java': ['OOP Concepts', 'Collections', 'Exception Handling', 'Multithreading', 'JDBC'],
    'Python': ['Data Types', 'OOP in Python', 'File Handling', 'Libraries', 'Decorators'],
    'DBMS': ['SQL Queries', 'Normalization', 'Transactions', 'Indexing', 'ER Diagram'],
  };

  String selectedSubject = 'Java';
  String selectedTopic = 'OOP Concepts';
  List<QuestionModel> questions = [];
  int currentIndex = 0;
  int score = 0;
  int? selectedAnswer;
  bool answered = false;
  bool loading = false;
  bool quizStarted = false;
  bool quizFinished = false;
  String? errorMessage;

  Future<void> loadQuestions() async {
    setState(() => loading = true);

    final raw = await AIService.generateQuestions(selectedTopic, 'aptitude', 5);
    // 👆 change 'aptitude' to 'technical' in technical_mcq_screen.dart

    if (raw.isEmpty) {
      setState(() => loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ AI failed to generate questions. Please try again.'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    setState(() {
      questions = raw.map((e) => QuestionModel.fromJson(e)).toList();
      loading = false;
      quizStarted = true;
      currentIndex = 0;
      score = 0;
      answered = false;
      selectedAnswer = null;
      quizFinished = false;
      var timeUp = false; // remove this line in technical_mcq_screen.dart
    });
  }

  void selectAnswer(int index) {
    if (answered || questions.isEmpty) return;
    setState(() {
      selectedAnswer = index;
      answered = true;
      if (index == questions[currentIndex].correctIndex) score++;
    });
  }

  void nextQuestion() {
    if (questions.isEmpty) return;

    if (currentIndex < questions.length - 1) {
      setState(() {
        currentIndex++;
        selectedAnswer = null;
        answered = false;
      });
    } else {
      setState(() => quizFinished = true);
      context.read<ProgressService>().updateTechnical(score, questions.length);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Technical MCQs'),
        backgroundColor: const Color(0xFF1A1A2E),
      ),
      body: loading
          ? _buildLoading()
          : errorMessage != null
              ? _buildError()
              : !quizStarted
                  ? _buildSelector()
                  : quizFinished
                      ? _buildResult()
                      : _buildQuiz(),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Color(0xFF00BCD4)),
          SizedBox(height: 16),
          Text('AI is generating questions...', style: TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            errorMessage!,
            style: const TextStyle(color: Colors.redAccent),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: loadQuestions,
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00BCD4)),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildSelector() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Subject',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Row(
            children: subjectTopics.keys.map((subject) {
              final selected = selectedSubject == subject;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: GestureDetector(
                  onTap: () => setState(() {
                    selectedSubject = subject;
                    selectedTopic = subjectTopics[subject]![0];
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFF00BCD4) : const Color(0xFF1A1A2E),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      subject,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          const Text(
            'Select Topic',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView(
              children: subjectTopics[selectedSubject]!.map((topic) {
                return GestureDetector(
                  onTap: () => setState(() => selectedTopic = topic),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: selectedTopic == topic
                          ? const Color(0xFF00BCD4).withOpacity(0.3)
                          : const Color(0xFF1A1A2E),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selectedTopic == topic ? const Color(0xFF00BCD4) : Colors.white12,
                      ),
                    ),
                    child: Text(
                      topic,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: loadQuestions,
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00BCD4)),
              child: const Text('Start Technical Quiz', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuiz() {
    if (questions.isEmpty || currentIndex >= questions.length) {
      return const Center(
        child: Text(
          'No questions available',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    final q = questions[currentIndex];
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$selectedSubject - Q ${currentIndex + 1}/${questions.length}',
                style: const TextStyle(color: Colors.white70),
              ),
              TimerWidget(
                key: ValueKey(currentIndex),
                seconds: 45,
                onTimeUp: () {
                  if (!answered) setState(() => answered = true);
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              q.question,
              style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.5),
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(q.options.length, (i) {
            Color color = const Color(0xFF1A1A2E);
            if (answered) {
              if (i == q.correctIndex) {
                color = Colors.green.withOpacity(0.3);
              } else if (i == selectedAnswer) {
                color = Colors.red.withOpacity(0.3);
              }
            }
            return GestureDetector(
              onTap: () => selectAnswer(i),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: answered && i == q.correctIndex ? Colors.green : Colors.white12,
                  ),
                ),
                child: Text(q.options[i], style: const TextStyle(color: Colors.white)),
              ),
            );
          }),
          if (answered) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Text(
                q.explanation,
                style: const TextStyle(color: Colors.lightBlueAccent, fontSize: 13),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: nextQuestion,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00BCD4)),
                child: Text(currentIndex < questions.length - 1 ? 'Next' : 'Finish'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildResult() {
    final percent = (score / questions.length * 100).round();
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            percent >= 60 ? 'Great Job' : 'Keep Practicing',
            style: const TextStyle(fontSize: 28, color: Colors.white),
          ),
          const SizedBox(height: 20),
          Text(
            'Score: $score/${questions.length}',
            style: const TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold),
          ),
          Text(
            '$percent%',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: percent >= 60 ? Colors.greenAccent : Colors.orangeAccent,
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () => setState(() {
              quizStarted = false;
              quizFinished = false;
            }),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00BCD4)),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }
}
