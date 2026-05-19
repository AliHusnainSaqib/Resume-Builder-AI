// lib/screens/resume/projects_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../models/resume_model.dart';
import '../../providers/resume_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key});

  void _showDialog(BuildContext context, {int? editIndex}) {
    final provider = context.read<ResumeProvider>();
    final entry = editIndex != null
        ? provider.resume.projects[editIndex]
        : ProjectEntry(id: const Uuid().v4());

    final titleCtrl = TextEditingController(text: entry.title);
    final techCtrl = TextEditingController(text: entry.technologies);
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
                Text(editIndex == null ? 'Add Project' : 'Edit Project',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Project Title',
                  controller: titleCtrl,
                  prefixIcon: Icons.folder_open,
                  validator: (v) =>
                      v!.trim().isEmpty ? 'Required' : null,
                ),
                AppTextField(
                  label: 'Technologies Used',
                  hint: 'e.g. Flutter, Firebase, Python',
                  controller: techCtrl,
                  prefixIcon: Icons.code,
                ),
                AppTextField(
                  label: 'Description',
                  hint: 'Describe what the project does and your role...',
                  controller: descCtrl,
                  maxLines: 4,
                ),
                ElevatedButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    final updated = ProjectEntry(
                      id: entry.id,
                      title: titleCtrl.text.trim(),
                      technologies: techCtrl.text.trim(),
                      description: descCtrl.text.trim(),
                    );
                    if (editIndex == null) {
                      provider.addProject(updated);
                    } else {
                      provider.updateProject(editIndex, updated);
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
    final list = provider.resume.projects;

    return Scaffold(
      appBar: AppBar(title: const Text('Projects')),
      body: list.isEmpty
          ? EmptyStateWidget(
              icon: Icons.folder_open,
              message: 'No projects added yet.\nTap + to showcase your work.',
              actionLabel: 'Add Project',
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
                      child:
                          Icon(Icons.folder_open, color: AppTheme.primary),
                    ),
                    title: Text(e.title,
                        style:
                            const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(e.technologies.isNotEmpty
                        ? '${e.technologies}\n${e.description}'
                        : e.description),
                    isThreeLine: true,
                    trailing: PopupMenuButton(
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        const PopupMenuItem(
                            value: 'delete', child: Text('Delete')),
                      ],
                      onSelected: (v) {
                        if (v == 'edit') _showDialog(context, editIndex: i);
                        if (v == 'delete') provider.removeProject(i);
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
