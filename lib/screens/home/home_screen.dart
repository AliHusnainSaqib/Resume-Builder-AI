// lib/screens/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/resume_provider.dart';
import '../../providers/theme_provider.dart';
import '../../theme/app_theme.dart';
import '../resume/personal_info_screen.dart';
import '../resume/education_screen.dart';
import '../resume/experience_screen.dart';
import '../resume/projects_screen.dart';
import '../resume/skills_screen.dart';
import '../resume/preview_screen.dart';
import '../resume/ai_suggestions_screen.dart';
import '../resume/template_screen.dart';
import '../auth/login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth   = context.watch<AuthProvider>();
    final resume = context.watch<ResumeProvider>();
    final theme  = context.watch<ThemeProvider>();

    final steps = [
      resume.resume.personalInfo.fullName.isNotEmpty,
      resume.resume.education.isNotEmpty,
      resume.resume.skills.isNotEmpty,
      resume.resume.experience.isNotEmpty || resume.resume.projects.isNotEmpty,
    ];
    final completed = steps.where((s) => s).length;
    final progress  = completed / steps.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resume Builder'),
        actions: [
          // Dark / Light toggle
          IconButton(
            icon: Icon(theme.isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: 'Toggle theme',
            onPressed: theme.toggleTheme,
          ),
          // Save button
          IconButton(
            icon: const Icon(Icons.save_outlined),
            tooltip: 'Save Resume',
            onPressed: () async {
              await resume.saveResume();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Resume saved successfully!'),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
          // Logout
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()));
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Welcome / Progress Card ───────────────────────────
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const CircleAvatar(
                        backgroundColor: AppTheme.primary,
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              resume.resume.personalInfo.fullName.isEmpty
                                  ? 'Welcome, Admin!'
                                  : 'Hi, ${resume.resume.personalInfo.fullName.split(' ').first}!',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text('Resume completion: $completed / ${steps.length} sections',
                                style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                          ],
                        ),
                      ),
                    ]),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 10,
                        backgroundColor: Colors.grey[200],
                        color: progress == 1.0 ? Colors.green : AppTheme.primary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('${(progress * 100).toInt()}% complete',
                        style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // ── Quick Actions ─────────────────────────────────────
            Row(children: [
              _QuickBtn(
                icon: Icons.preview_rounded,
                label: 'Preview',
                color: AppTheme.primary,
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const PreviewScreen())),
              ),
              const SizedBox(width: 8),
              _QuickBtn(
                icon: Icons.auto_awesome,
                label: 'AI Tips',
                color: const Color(0xFF00BFA5),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AiSuggestionsScreen())),
              ),
              const SizedBox(width: 8),
              _QuickBtn(
                icon: Icons.palette_outlined,
                label: 'Style',
                color: const Color(0xFFFF6B6B),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const TemplateScreen())),
              ),
            ]),

            const SizedBox(height: 20),

            Text('Resume Sections',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            // ── Section Tiles ─────────────────────────────────────
            _SectionTile(
              icon: Icons.person_outline,
              title: 'Personal Information',
              subtitle: resume.resume.personalInfo.fullName.isEmpty
                  ? 'Tap to fill in your details'
                  : resume.resume.personalInfo.fullName,
              isDone: resume.resume.personalInfo.fullName.isNotEmpty,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const PersonalInfoScreen())),
            ),
            _SectionTile(
              icon: Icons.school_outlined,
              title: 'Education',
              subtitle: resume.resume.education.isEmpty
                  ? 'Add your degrees & qualifications'
                  : '${resume.resume.education.length} entr${resume.resume.education.length == 1 ? "y" : "ies"} added',
              isDone: resume.resume.education.isNotEmpty,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const EducationScreen())),
            ),
            _SectionTile(
              icon: Icons.work_outline,
              title: 'Work Experience',
              subtitle: resume.resume.experience.isEmpty
                  ? 'Add internships & jobs'
                  : '${resume.resume.experience.length} entr${resume.resume.experience.length == 1 ? "y" : "ies"} added',
              isDone: resume.resume.experience.isNotEmpty,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ExperienceScreen())),
            ),
            _SectionTile(
              icon: Icons.folder_open_outlined,
              title: 'Projects',
              subtitle: resume.resume.projects.isEmpty
                  ? 'Showcase your projects'
                  : '${resume.resume.projects.length} project${resume.resume.projects.length == 1 ? "" : "s"} added',
              isDone: resume.resume.projects.isNotEmpty,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ProjectsScreen())),
            ),
            _SectionTile(
              icon: Icons.psychology_outlined,
              title: 'Skills',
              subtitle: resume.resume.skills.isEmpty
                  ? 'List your technical skills'
                  : '${resume.resume.skills.length} skill${resume.resume.skills.length == 1 ? "" : "s"} added',
              isDone: resume.resume.skills.isNotEmpty,
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SkillsScreen())),
            ),

            const SizedBox(height: 16),

            // ── Save Button ───────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: resume.isLoading
                    ? null
                    : () async {
                        await resume.saveResume();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Resume saved to local storage!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      },
                icon: const Icon(Icons.save),
                label: const Text('Save Resume'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ── Quick Action Button ────────────────────────────────────────────────────────
class _QuickBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 12)),
          ]),
        ),
      ),
    );
  }
}

// ── Section Tile ───────────────────────────────────────────────────────────────
class _SectionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDone;
  final VoidCallback onTap;

  const _SectionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isDone
              ? AppTheme.primary.withOpacity(0.15)
              : Colors.grey.withOpacity(0.12),
          child: Icon(icon,
              color: isDone ? AppTheme.primary : Colors.grey, size: 22),
        ),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Text(subtitle,
            style: TextStyle(fontSize: 12, color: Colors.grey[500])),
        trailing: Icon(
          isDone ? Icons.check_circle_rounded : Icons.arrow_forward_ios_rounded,
          color: isDone ? Colors.green : Colors.grey[400],
          size: isDone ? 22 : 16,
        ),
        onTap: onTap,
      ),
    );
  }
}
