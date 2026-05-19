// lib/providers/resume_provider.dart
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/resume_model.dart';
import '../services/database_service.dart';
import '../services/ai_suggestion_service.dart';

class ResumeProvider extends ChangeNotifier {
  ResumeModel _resume = ResumeModel(id: const Uuid().v4());
  List<AiSuggestion> _suggestions = [];
  bool _isLoading   = false;
  String? _errorMessage;

  ResumeModel get resume        => _resume;
  List<AiSuggestion> get suggestions => _suggestions;
  bool get isLoading            => _isLoading;
  String? get errorMessage      => _errorMessage;

  final DatabaseService   _db        = DatabaseService();
  final AiSuggestionService _aiService = AiSuggestionService();

  // ── Personal Info ──────────────────────────────────────────────
  void updatePersonalInfo(PersonalInfo info) {
    _resume.personalInfo = info;
    notifyListeners();
  }

  // ── Education ──────────────────────────────────────────────────
  void addEducation(EducationEntry e)             { _resume.education.add(e);       notifyListeners(); }
  void updateEducation(int i, EducationEntry e)   { _resume.education[i] = e;       notifyListeners(); }
  void removeEducation(int i)                     { _resume.education.removeAt(i);  notifyListeners(); }

  // ── Experience ─────────────────────────────────────────────────
  void addExperience(ExperienceEntry e)           { _resume.experience.add(e);      notifyListeners(); }
  void updateExperience(int i, ExperienceEntry e) { _resume.experience[i] = e;      notifyListeners(); }
  void removeExperience(int i)                    { _resume.experience.removeAt(i); notifyListeners(); }

  // ── Projects ───────────────────────────────────────────────────
  void addProject(ProjectEntry e)                 { _resume.projects.add(e);        notifyListeners(); }
  void updateProject(int i, ProjectEntry e)       { _resume.projects[i] = e;        notifyListeners(); }
  void removeProject(int i)                       { _resume.projects.removeAt(i);   notifyListeners(); }

  // ── Skills ─────────────────────────────────────────────────────
  void addSkill(String s) {
    if (!_resume.skills.contains(s)) {
      _resume.skills.add(s);
      notifyListeners();
    }
  }
  void removeSkill(String s) { _resume.skills.remove(s); notifyListeners(); }

  // ── Template & Style ───────────────────────────────────────────
  void setTemplate(String t)    { _resume.templateId    = t; notifyListeners(); }
  void setPrimaryColor(String c){ _resume.primaryColor  = c; notifyListeners(); }
  void setFontFamily(String f)  { _resume.fontFamily    = f; notifyListeners(); }

  // ── AI Suggestions ─────────────────────────────────────────────
  Future<void> fetchSuggestions() async {
    _isLoading = true;
    notifyListeners();
    try {
      _suggestions = await _aiService.getSuggestions(_resume);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Save to SQLite ─────────────────────────────────────────────
  Future<void> saveResume() async {
    _isLoading = true;
    notifyListeners();
    try {
      _resume.lastUpdated = DateTime.now();
      await _db.saveResume(_resume);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Load from SQLite ───────────────────────────────────────────
  Future<void> loadResume() async {
    _isLoading = true;
    notifyListeners();
    try {
      final loaded = await _db.loadResume();
      if (loaded != null) _resume = loaded;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Reset ──────────────────────────────────────────────────────
  void resetResume() {
    _resume      = ResumeModel(id: const Uuid().v4());
    _suggestions = [];
    notifyListeners();
  }
}
