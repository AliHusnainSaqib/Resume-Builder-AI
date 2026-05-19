// lib/screens/resume/experience_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/resume_model.dart';
import '../../providers/resume_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class ExperienceScreen extends StatelessWidget {
  const ExperienceScreen({super.key});

  void _showDialog(BuildContext context, {int? editIndex}) {
    final provider = context.read<ResumeProvider>();
    final entry = editIndex != null
        ? provider.resume.experience[editIndex]
        : ExperienceEntry(id: const Uuid().v4());

    final titleCtrl = TextEditingController(text: entry.jobTitle);
    final compCtrl = TextEditingController(text: entry.company);
    final startCtrl = TextEditingController(text: entry.startDate);
    final endCtrl = TextEditingController(text: entry.endDate);
    final descCtrl = TextEditingController(text: entry.description);
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2))),
                Text(
                    editIndex == null ? 'Add Experience' : 'Edit Experience',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Job Title',
                  controller: titleCtrl,
                  prefixIcon: Icons.work_outline,
                  validator: (v) =>
                      v!.trim().isEmpty ? 'Required' : null,
                ),
                AppTextField(
                  label: 'Company',
                  controller: compCtrl,
                  prefixIcon: Icons.business,
                  validator: (v) =>
                      v!.trim().isEmpty ? 'Required' : null,
                ),
                Row(children: [
                  Expanded(
                      child: AppTextField(
                          label: 'Start Date', controller: startCtrl)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: AppTextField(
                          label: 'End Date (or Present)',
                          controller: endCtrl)),
                ]),
                AppTextField(
                  label: 'Description',
                  hint: 'Describe your responsibilities and achievements...',
                  controller: descCtrl,
                  maxLines: 4,
                ),
                ElevatedButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    final updated = ExperienceEntry(
                      id: entry.id,
                      jobTitle: titleCtrl.text.trim(),
                      company: compCtrl.text.trim(),
                      startDate: startCtrl.text.trim(),
                      endDate: endCtrl.text.trim(),
                      description: descCtrl.text.trim(),
                    );
                    if (editIndex == null) {
                      provider.addExperience(updated);
                    } else {
                      provider.updateExperience(editIndex, updated);
                    }
                    Navigator.pop(ctx);
                  },
                  child: Text(editIndex == null ? 'Add' : 'Update'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResumeProvider>();
    final list = provider.resume.experience;

    return Scaffold(
      appBar: AppBar(title: const Text('Work Experience')),
      body: list.isEmpty
          ? EmptyStateWidget(
              icon: Icons.work_outline,
              message: 'No experience added yet.\nTap + to add your first job.',
              actionLabel: 'Add Experience',
              onAction: () => _showDialog(context),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final e = list[i];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0x1A6C63FF),
                      child: Icon(Icons.work, color: AppTheme.primary),
                    ),
                    title: Text(e.jobTitle,
                        style:
                            const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${e.company}\n${e.startDate} – ${e.endDate}'),
                    isThreeLine: true,
                    trailing: PopupMenuButton(
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        const PopupMenuItem(
                            value: 'delete', child: Text('Delete')),
                      ],
                      onSelected: (v) {
                        if (v == 'edit') _showDialog(context, editIndex: i);
                        if (v == 'delete') provider.removeExperience(i);
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showDialog(context),
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
