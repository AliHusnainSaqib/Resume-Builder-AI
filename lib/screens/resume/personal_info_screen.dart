// lib/screens/resume/personal_info_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/resume_model.dart';
import '../../providers/resume_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _summaryCtrl;
  String? _photoPath;

  @override
  void initState() {
    super.initState();
    final info = context.read<ResumeProvider>().resume.personalInfo;
    _nameCtrl = TextEditingController(text: info.fullName);
    _phoneCtrl = TextEditingController(text: info.phone);
    _emailCtrl = TextEditingController(text: info.email);
    _addressCtrl = TextEditingController(text: info.address);
    _summaryCtrl = TextEditingController(text: info.summary);
    _photoPath = info.profilePhotoPath;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _summaryCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (img != null) setState(() => _photoPath = img.path);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ResumeProvider>().updatePersonalInfo(PersonalInfo(
      fullName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      summary: _summaryCtrl.text.trim(),
      profilePhotoPath: _photoPath,
    ));
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Personal info saved!'), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Information'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Profile Photo
              Center(
                child: GestureDetector(
                  onTap: _pickPhoto,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 56,
                        backgroundColor: AppTheme.primary.withOpacity(0.2),
                        backgroundImage: _photoPath != null
                            ? FileImage(File(_photoPath!))
                            : null,
                        child: _photoPath == null
                            ? const Icon(Icons.person,
                                size: 56, color: AppTheme.primary)
                            : null,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: AppTheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt,
                              color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text('Tap to upload photo',
                  style: TextStyle(color: Colors.grey[500], fontSize: 13)),
              const SizedBox(height: 24),

              SectionCard(
                title: 'Basic Details',
                icon: Icons.person_outline,
                child: Column(
                  children: [
                    AppTextField(
                      label: 'Full Name',
                      controller: _nameCtrl,
                      prefixIcon: Icons.badge_outlined,
                      validator: (v) =>
                          v!.trim().isEmpty ? 'Name is required' : null,
                    ),
                    AppTextField(
                      label: 'Phone Number',
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icons.phone_outlined,
                    ),
                    AppTextField(
                      label: 'Email Address',
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icons.email_outlined,
                      validator: (v) =>
                          v!.contains('@') ? null : 'Enter a valid email',
                    ),
                    AppTextField(
                      label: 'Address / City',
                      controller: _addressCtrl,
                      prefixIcon: Icons.location_on_outlined,
                    ),
                  ],
                ),
              ),

              SectionCard(
                title: 'Professional Summary',
                icon: Icons.notes,
                child: AppTextField(
                  label: 'Summary',
                  hint: 'A 2–3 sentence overview of your background and goals...',
                  controller: _summaryCtrl,
                  maxLines: 4,
                ),
              ),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _save,
                child: const Text('Save Personal Info'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
