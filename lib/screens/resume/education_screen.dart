// lib/screens/resume/education_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/resume_model.dart';
import '../../providers/resume_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class EducationScreen extends StatelessWidget {
  const EducationScreen({super.key});

  void _showDialog(BuildContext context, {int? editIndex}) {
    final provider = context.read<ResumeProvider>();
    final entry = editIndex != null
        ? provider.resume.education[editIndex]
        : EducationEntry(id: const Uuid().v4());

    final degreeCtrl = TextEditingController(text: entry.degree);
    final instCtrl = TextEditingController(text: entry.institution);
    final startCtrl = TextEditingController(text: entry.startYear);
    final endCtrl = TextEditingController(text: entry.endYear);
    final gpaCtrl = TextEditingController(text: entry.gpa);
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
              Text(editIndex == null ? 'Add Education' : 'Edit Education',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Degree / Qualification',
                controller: degreeCtrl,
                prefixIcon: Icons.school_outlined,
                validator: (v) =>
                    v!.trim().isEmpty ? 'Required' : null,
              ),
              AppTextField(
                label: 'Institution',
                controller: instCtrl,
                prefixIcon: Icons.business_outlined,
                validator: (v) =>
                    v!.trim().isEmpty ? 'Required' : null,
              ),
              Row(children: [
                Expanded(
                    child: AppTextField(
                        label: 'Start Year',
                        controller: startCtrl,
                        keyboardType: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(
                    child: AppTextField(
                        label: 'End Year',
                        controller: endCtrl,
                        keyboardType: TextInputType.number)),
              ]),
              AppTextField(
                  label: 'GPA / Grade (optional)',
                  controller: gpaCtrl,
                  keyboardType: TextInputType.number),
              ElevatedButton(
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  final updated = EducationEntry(
                    id: entry.id,
                    degree: degreeCtrl.text.trim(),
                    institution: instCtrl.text.trim(),
                    startYear: startCtrl.text.trim(),
                    endYear: endCtrl.text.trim(),
                    gpa: gpaCtrl.text.trim(),
                  );
                  if (editIndex == null) {
                    provider.addEducation(updated);
                  } else {
                    provider.updateEducation(editIndex, updated);
                  }
                  Navigator.pop(ctx);
                },
                child: Text(editIndex == null ? 'Add' : 'Update'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResumeProvider>();
    final education = provider.resume.education;

    return Scaffold(
      appBar: AppBar(title: const Text('Education')),
      body: education.isEmpty
          ? EmptyStateWidget(
              icon: Icons.school_outlined,
              message: 'No education entries yet.\nTap + to add one.',
              actionLabel: 'Add Education',
              onAction: () => _showDialog(context),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: education.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) {
                final e = education[i];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: Color(0x1A6C63FF),
                      child: Icon(Icons.school, color: AppTheme.primary),
                    ),
                    title: Text(e.degree,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                        '${e.institution}\n${e.startYear} – ${e.endYear}'
                        '${e.gpa.isNotEmpty ? ' | GPA: ${e.gpa}' : ''}'),
                    isThreeLine: true,
                    trailing: PopupMenuButton(
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        const PopupMenuItem(
                            value: 'delete', child: Text('Delete')),
                      ],
                      onSelected: (v) {
                        if (v == 'edit') _showDialog(context, editIndex: i);
                        if (v == 'delete') provider.removeEducation(i);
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
