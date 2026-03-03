import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/question_model.dart';
import '../services/ai_service.dart';
import '../services/progress_service.dart';

class AptitudeQuizScreen extends StatefulWidget {
  const AptitudeQuizScreen({super.key});

  @override
  State<AptitudeQuizScreen> createState() => _AptitudeQuizScreenState();
}

class _AptitudeQuizScreenState extends State<AptitudeQuizScreen> {
  final List<String> topics = [
    'Number System',
    'Percentages',
    'Time & Work',
    'Speed & Distance',
    'Probability',
    'Logical Reasoning'
  ];

  String selectedTopic = 'Number System';
  List<QuestionModel> questions = [];

  int currentIndex = 0;
  int score = 0;
  int? selectedAnswer;

  bool answered = false;
  bool loading = false;
  bool quizStarted = false;
  bool quizFinished = false;
  bool timeUp = false;
  String? errorMessage;

  // ================= LOAD QUESTIONS =================

  Future<void> loadQuestions() async {
    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {
      final raw =
      await AIService.generateQuestions(selectedTopic, 'aptitude', 5);

      if (raw.isEmpty) {
        setState(() {
          errorMessage = "AI failed to generate questions. Try again.";
          loading = false;
        });
        return;
      }

      setState(() {
        questions =
            raw.map<QuestionModel>((e) => QuestionModel.fromJson(e)).toList();

        currentIndex = 0;
        score = 0;
        selectedAnswer = null;
        answered = false;
        quizFinished = false;
        quizStarted = true;
        timeUp = false;
        loading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = "Something went wrong. Please try again.";
        loading = false;
      });
    }
  }

  // ================= SELECT ANSWER =================

  void selectAnswer(int index) {
    if (answered || timeUp || questions.isEmpty) return;

    setState(() {
      selectedAnswer = index;
      answered = true;

      if (index == questions[currentIndex].correctIndex) {
        score++;
      }
    });
  }

  // ================= NEXT QUESTION =================

  void nextQuestion() {
    if (questions.isEmpty) return;

    if (currentIndex < questions.length - 1) {
      setState(() {
        currentIndex++;
        selectedAnswer = null;
        answered = false;
        timeUp = false;
      });
    } else {
      setState(() => quizFinished = true);

      context
          .read<ProgressService>()
          .updateAptitude(score, questions.length);
    }
  }

  // ================= BUILD =================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Aptitude Quiz'),
        backgroundColor: const Color(0xFF1A1A2E),
      ),
      body: loading
          ? _buildLoading()
          : errorMessage != null
          ? _buildError()
          : !quizStarted
          ? _buildTopicSelector()
          : quizFinished
          ? _buildResult()
          : _buildQuiz(),
    );
  }

  // ================= LOADING =================

  Widget _buildLoading() {
    return const Center(
      child: CircularProgressIndicator(
        color: Color(0xFF6C63FF),
      ),
    );
  }

  // ================= ERROR =================

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(errorMessage!,
              style: const TextStyle(color: Colors.redAccent)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: loadQuestions,
            child: const Text("Retry"),
          )
        ],
      ),
    );
  }

  // ================= TOPIC SELECTOR =================

  Widget _buildTopicSelector() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Select Topic',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: topics.length,
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => setState(() => selectedTopic = topics[i]),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: selectedTopic == topics[i]
                        ? const Color(0xFF6C63FF)
                        : const Color(0xFF1A1A2E),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    topics[i],
                    style:
                    const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: loadQuestions,
              child: const Text('Start Quiz 🚀'),
            ),
          ),
        ],
      ),
    );
  }

  // ================= QUIZ =================

  Widget _buildQuiz() {
    if (questions.isEmpty || currentIndex >= questions.length) {
      return const Center(
        child: Text("No Questions Available",
            style: TextStyle(color: Colors.white)),
      );
    }

    final q = questions[currentIndex];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Q ${currentIndex + 1}/${questions.length}',
              style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 20),
          Text(q.question,
              style: const TextStyle(color: Colors.white, fontSize: 16)),
          const SizedBox(height: 20),
          ...List.generate(q.options.length, (i) {
            return GestureDetector(
              onTap: () => selectAnswer(i),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A2E),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(q.options[i],
                    style:
                    const TextStyle(color: Colors.white)),
              ),
            );
          }),
          if (answered)
            ElevatedButton(
              onPressed: nextQuestion,
              child: Text(currentIndex < questions.length - 1
                  ? 'Next'
                  : 'Finish'),
            )
        ],
      ),
    );
  }

  // ================= RESULT =================

  Widget _buildResult() {
    final percent =
    questions.isEmpty ? 0 : (score / questions.length * 100).round();

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Score: $score / ${questions.length}',
              style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 20),
          Text('$percent%',
              style: const TextStyle(
                  fontSize: 40,
                  color: Colors.greenAccent)),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              setState(() {
                quizStarted = false;
                quizFinished = false;
                questions.clear();
              });
            },
            child: const Text('Try Again'),
          )
        ],
      ),
    );
  }
}