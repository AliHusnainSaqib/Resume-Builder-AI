// lib/screens/resume/ai_suggestions_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/resume_provider.dart';
import '../../services/ai_suggestion_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class AiSuggestionsScreen extends StatefulWidget {
  const AiSuggestionsScreen({super.key});

  @override
  State<AiSuggestionsScreen> createState() => _AiSuggestionsScreenState();
}

class _AiSuggestionsScreenState extends State<AiSuggestionsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ResumeProvider>().fetchSuggestions();
    });
  }

  IconData _iconForType(SuggestionType type) {
    switch (type) {
      case SuggestionType.actionWord:
        return Icons.bolt_rounded;
      case SuggestionType.weakDescription:
        return Icons.warning_amber_rounded;
      case SuggestionType.missingSection:
        return Icons.add_circle_outline;
      case SuggestionType.tone:
        return Icons.record_voice_over;
    }
  }

  Color _colorForType(SuggestionType type) {
    switch (type) {
      case SuggestionType.actionWord:
        return const Color(0xFF6C63FF);
      case SuggestionType.weakDescription:
        return const Color(0xFFF59E0B);
      case SuggestionType.missingSection:
        return const Color(0xFFEF4444);
      case SuggestionType.tone:
        return const Color(0xFF10B981);
    }
  }

  String _labelForType(SuggestionType type) {
    switch (type) {
      case SuggestionType.actionWord:
        return 'Action Words';
      case SuggestionType.weakDescription:
        return 'Improve This';
      case SuggestionType.missingSection:
        return 'Missing';
      case SuggestionType.tone:
        return 'Tone';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResumeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Suggestions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => provider.fetchSuggestions(),
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppTheme.primary),
                  SizedBox(height: 16),
                  Text('Analyzing your resume...'),
                ],
              ),
            )
          : provider.suggestions.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.auto_awesome,
                  message: 'No suggestions available.\nFill in more sections first.',
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Header
                    Card(
                      color: AppTheme.primary.withOpacity(0.08),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            const Icon(Icons.auto_awesome,
                                color: AppTheme.primary, size: 32),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${provider.suggestions.length} Suggestions Found',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                  const Text(
                                    'Apply these to improve your resume score.',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    ...provider.suggestions.map((s) {
                      final color = _colorForType(s.type);
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: color.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(_iconForType(s.type),
                                            color: color, size: 14),
                                        const SizedBox(width: 4),
                                        Text(_labelForType(s.type),
                                            style: TextStyle(
                                                color: color,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(s.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14)),
                              const SizedBox(height: 4),
                              Text(s.message,
                                  style: TextStyle(
                                      fontSize: 13, color: Colors.grey[700])),
                              if (s.fix != null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: color.withOpacity(0.06),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: color.withOpacity(0.3)),
                                  ),
                                  child: Text(
                                    '💡 ${s.fix}',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: color,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
    );
  }
}
