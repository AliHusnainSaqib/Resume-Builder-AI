// lib/screens/resume/template_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/resume_provider.dart';
import '../../theme/app_theme.dart';

class TemplateScreen extends StatelessWidget {
  const TemplateScreen({super.key});

  static const _templates = [
    {'id': 'template_1', 'name': 'Classic Pro', 'desc': 'Clean & professional'},
    {'id': 'template_2', 'name': 'Modern Blue', 'desc': 'Bold & contemporary'},
    {'id': 'template_3', 'name': 'Minimal', 'desc': 'Simple & elegant'},
  ];

  static const _colors = [
    {'hex': '6C63FF', 'name': 'Purple'},
    {'hex': '2563EB', 'name': 'Blue'},
    {'hex': '16A34A', 'name': 'Green'},
    {'hex': 'DC2626', 'name': 'Red'},
    {'hex': 'EA580C', 'name': 'Orange'},
    {'hex': '0F172A', 'name': 'Dark'},
  ];

  static const _fonts = ['Poppins', 'Roboto', 'Lato', 'OpenSans'];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResumeProvider>();
    final resume = provider.resume;

    return Scaffold(
      appBar: AppBar(title: const Text('Template & Style')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Template Selection ─────────────────────────────────
            _sectionHeader(context, 'Resume Template', Icons.style_outlined),
            const SizedBox(height: 8),
            SizedBox(
              height: 130,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _templates.length,
                itemBuilder: (_, i) {
                  final t = _templates[i];
                  final selected = resume.templateId == t['id'];
                  return GestureDetector(
                    onTap: () => provider.setTemplate(t['id']!),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(right: 12),
                      width: 120,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: selected ? AppTheme.primary : Colors.grey[300]!,
                          width: selected ? 2.5 : 1,
                        ),
                        borderRadius: BorderRadius.circular(14),
                        color: selected
                            ? AppTheme.primary.withOpacity(0.08)
                            : null,
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.insert_drive_file_outlined,
                              size: 40,
                              color: selected
                                  ? AppTheme.primary
                                  : Colors.grey[400]),
                          const SizedBox(height: 8),
                          Text(t['name']!,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: selected ? AppTheme.primary : null,
                                fontSize: 13,
                              )),
                          Text(t['desc']!,
                              style: TextStyle(
                                  fontSize: 10, color: Colors.grey[500]),
                              textAlign: TextAlign.center),
                          if (selected)
                            const Icon(Icons.check_circle,
                                color: AppTheme.primary, size: 18),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // ── Color Theme ────────────────────────────────────────
            _sectionHeader(context, 'Primary Color', Icons.palette_outlined),
            const SizedBox(height: 12),
            Wrap(
              spacing: 14,
              runSpacing: 12,
              children: _colors.map((c) {
                final selected = resume.primaryColor == c['hex'];
                final color = Color(int.parse('FF${c['hex']}', radix: 16));
                return GestureDetector(
                  onTap: () => provider.setPrimaryColor(c['hex']!),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? Colors.black54 : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: selected
                              ? [BoxShadow(color: color.withOpacity(0.5), blurRadius: 8)]
                              : [],
                        ),
                        child: selected
                            ? const Icon(Icons.check, color: Colors.white, size: 20)
                            : null,
                      ),
                      const SizedBox(height: 4),
                      Text(c['name']!,
                          style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // ── Font Family ────────────────────────────────────────
            _sectionHeader(context, 'Font Style', Icons.text_fields),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              children: _fonts
                  .map((f) => ChoiceChip(
                        label: Text(f),
                        selected: resume.fontFamily == f,
                        selectedColor: AppTheme.primary,
                        labelStyle: TextStyle(
                          color: resume.fontFamily == f
                              ? Colors.white
                              : null,
                        ),
                        onSelected: (_) => provider.setFontFamily(f),
                      ))
                  .toList(),
            ),

            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.check),
              label: const Text('Apply Style'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(BuildContext ctx, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primary, size: 20),
        const SizedBox(width: 8),
        Text(title,
            style: Theme.of(ctx)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
