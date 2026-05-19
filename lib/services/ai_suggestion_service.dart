// lib/services/ai_suggestion_service.dart
import '../models/resume_model.dart';

enum SuggestionType { actionWord, weakDescription, missingSection, tone }

class AiSuggestion {
  final SuggestionType type;
  final String title;
  final String message;
  final String? fix;

  AiSuggestion({
    required this.type,
    required this.title,
    required this.message,
    this.fix,
  });
}

class AiSuggestionService {
  static const List<String> _strongActionWords = [
    'Developed', 'Managed', 'Designed', 'Implemented', 'Led', 'Built',
    'Optimized', 'Created', 'Delivered', 'Launched', 'Architected',
    'Collaborated', 'Resolved', 'Improved', 'Established', 'Streamlined',
  ];

  static const List<String> _weakWords = [
    'helped', 'did', 'worked on', 'assisted', 'was responsible',
    'participated', 'contributed to', 'dealt with',
  ];

  Future<List<AiSuggestion>> getSuggestions(ResumeModel resume) async {
    // Simulate a small async delay (real app could call an AI API here)
    await Future.delayed(const Duration(milliseconds: 800));

    final suggestions = <AiSuggestion>[];

    // ── Missing sections check ──────────────────────────────────
    if (resume.personalInfo.summary == null ||
        resume.personalInfo.summary!.trim().isEmpty) {
      suggestions.add(AiSuggestion(
        type: SuggestionType.missingSection,
        title: 'Add a Professional Summary',
        message:
            'A short 2–3 sentence summary at the top dramatically improves recruiter attention.',
        fix: 'Add summary in Personal Info section.',
      ));
    }

    if (resume.skills.isEmpty) {
      suggestions.add(AiSuggestion(
        type: SuggestionType.missingSection,
        title: 'Skills Section is Empty',
        message:
            'Listing 5–10 relevant skills helps ATS systems match your profile to job descriptions.',
      ));
    }

    if (resume.experience.isEmpty && resume.projects.isEmpty) {
      suggestions.add(AiSuggestion(
        type: SuggestionType.missingSection,
        title: 'Add Experience or Projects',
        message:
            'Recruiters look for practical experience. Add at least one project or internship.',
      ));
    }

    // ── Experience descriptions check ──────────────────────────
    for (final exp in resume.experience) {
      final desc = exp.description.toLowerCase();

      // Weak word check
      for (final weak in _weakWords) {
        if (desc.contains(weak)) {
          suggestions.add(AiSuggestion(
            type: SuggestionType.weakDescription,
            title: 'Weak Language Detected',
            message:
                '"${exp.jobTitle}" description uses weak phrasing ("$weak"). '
                'Replace with strong action words.',
            fix:
                'Try: ${_strongActionWords.take(4).join(", ")}...',
          ));
          break;
        }
      }

      // Short description check
      if (exp.description.trim().split(' ').length < 8) {
        suggestions.add(AiSuggestion(
          type: SuggestionType.weakDescription,
          title: 'Description Too Short',
          message:
              '"${exp.jobTitle}" at ${exp.company} has a very brief description. '
              'Add quantifiable achievements (e.g., "Improved load time by 30%").',
        ));
      }
    }

    // ── Project descriptions check ──────────────────────────────
    for (final proj in resume.projects) {
      if (proj.description.trim().split(' ').length < 8) {
        suggestions.add(AiSuggestion(
          type: SuggestionType.weakDescription,
          title: 'Project Description Too Short',
          message:
              '"${proj.title}" needs a more detailed description. '
              'Mention the problem solved, tools used, and outcome.',
        ));
      }
    }

    // ── Action word recommendations ─────────────────────────────
    suggestions.add(AiSuggestion(
      type: SuggestionType.actionWord,
      title: 'Recommended Action Words',
      message:
          'Start bullet points with strong verbs to sound more impactful.',
      fix: _strongActionWords.join(', '),
    ));

    return suggestions;
  }
}
