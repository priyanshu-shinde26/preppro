import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressService extends ChangeNotifier {
  int aptitudeScore = 0;
  int technicalScore = 0;
  int aptitudeAttempted = 0;
  int technicalAttempted = 0;
  int resumesBuilt = 0;
  int interviewPracticed = 0;

  ProgressService() {
    loadProgress();
  }

  Future<void> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    aptitudeScore = prefs.getInt('aptitudeScore') ?? 0;
    technicalScore = prefs.getInt('technicalScore') ?? 0;
    aptitudeAttempted = prefs.getInt('aptitudeAttempted') ?? 0;
    technicalAttempted = prefs.getInt('technicalAttempted') ?? 0;
    resumesBuilt = prefs.getInt('resumesBuilt') ?? 0;
    interviewPracticed = prefs.getInt('interviewPracticed') ?? 0;
    notifyListeners();
  }

  Future<void> updateAptitude(int score, int total) async {
    aptitudeScore += score;
    aptitudeAttempted += total;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('aptitudeScore', aptitudeScore);
    await prefs.setInt('aptitudeAttempted', aptitudeAttempted);
    notifyListeners();
  }

  Future<void> updateTechnical(int score, int total) async {
    technicalScore += score;
    technicalAttempted += total;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('technicalScore', technicalScore);
    await prefs.setInt('technicalAttempted', technicalAttempted);
    notifyListeners();
  }

  Future<void> incrementResume() async {
    resumesBuilt++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('resumesBuilt', resumesBuilt);
    notifyListeners();
  }

  Future<void> incrementInterview() async {
    interviewPracticed++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('interviewPracticed', interviewPracticed);
    notifyListeners();
  }

  double get aptitudePercent =>
      aptitudeAttempted == 0 ? 0 : aptitudeScore / aptitudeAttempted;

  double get technicalPercent =>
      technicalAttempted == 0 ? 0 : technicalScore / technicalAttempted;
}