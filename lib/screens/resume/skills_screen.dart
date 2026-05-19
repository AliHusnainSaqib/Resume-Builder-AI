// lib/screens/resume/skills_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/resume_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class SkillsScreen extends StatefulWidget {
  const SkillsScreen({super.key});

  @override
  State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  final _skillCtrl = TextEditingController();

  static const List<String> _suggested = [
    'Flutter', 'Dart', 'Python', 'Machine Learning', 'Firebase',
    'REST APIs', 'Git', 'SQL', 'TensorFlow', 'React', 'Node.js',
    'Java', 'C++', 'UI/UX Design', 'Data Analysis', 'Kotlin',
  ];

  void _addSkill(String skill) {
    if (skill.trim().isEmpty) return;
    context.read<ResumeProvider>().addSkill(skill.trim());
    _skillCtrl.clear();
  }

  @override
  void dispose() {
    _skillCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResumeProvider>();
    final skills = provider.resume.skills;

    return Scaffold(
      appBar: AppBar(title: const Text('Skills')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Add skill input
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _skillCtrl,
                        decoration: const InputDecoration(
                          hintText: 'Type a skill and press Add',
                          border: OutlineInputBorder(),
                          labelText: 'Add Skill',
                        ),
                        onSubmitted: _addSkill,
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(60, 54),
                      ),
                      onPressed: () => _addSkill(_skillCtrl.text),
                      child: const Text('Add'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Current skills
            if (skills.isNotEmpty) ...[
              Text('Your Skills (${skills.length})',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: skills
                        .map((s) => SkillChip(
                              label: s,
                              onDelete: () =>
                                  provider.removeSkill(s),
                            ))
                        .toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ] else ...[
              const EmptyStateWidget(
                icon: Icons.psychology_outlined,
                message: 'No skills added yet.',
              ),
            ],

            // Suggested skills
            Text('Suggested Skills',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('Tap to quickly add a skill',
                style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _suggested
                      .where((s) => !skills.contains(s))
                      .map((s) => ActionChip(
                            label: Text(s),
                            avatar:
                                const Icon(Icons.add, size: 16),
                            onPressed: () => _addSkill(s),
                            backgroundColor:
                                AppTheme.primary.withOpacity(0.08),
                            side: BorderSide.none,
                          ))
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
