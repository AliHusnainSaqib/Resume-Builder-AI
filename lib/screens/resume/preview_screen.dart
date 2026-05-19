// lib/screens/resume/preview_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/resume_provider.dart';
import '../../services/pdf_service.dart';

class PreviewScreen extends StatefulWidget {
  const PreviewScreen({super.key});
  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  bool _downloading = false;

  Future<void> _download() async {
    setState(() => _downloading = true);
    try {
      final resume = context.read<ResumeProvider>().resume;
      await PdfService().downloadResume(resume);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 10),
            Text('Resume downloaded successfully!'),
          ]),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Download failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _share() async {
    try {
      final resume = context.read<ResumeProvider>().resume;
      await PdfService().shareResume(resume);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final resume  = context.watch<ResumeProvider>().resume;
    final accent  = Color(int.parse('FF${resume.primaryColor}', radix: 16));
    final info    = resume.personalInfo;

    return Scaffold(
      backgroundColor: const Color(0xFFEEEFF4),
      appBar: AppBar(
        title: const Text('Resume Preview'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Share PDF',
            onPressed: _share,
          ),
        ],
      ),

      // ── Big Download Button at bottom ────────────────────────────
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            height: 56,
            child: ElevatedButton.icon(
              onPressed: _downloading ? null : _download,
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                elevation: 6,
                shadowColor: accent.withOpacity(0.4),
              ),
              icon: _downloading
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5))
                  : const Icon(Icons.download_rounded, size: 26),
              label: Text(
                _downloading ? 'Generating PDF...' : 'Download Resume PDF',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            // ── A4 paper shadow card ──────────────────────────────
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.18),
                      blurRadius: 24,
                      offset: const Offset(0, 8)),
                  BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2)),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // ════════ LEFT SIDEBAR ════════════════════════════
                  Container(
                    width: 190,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(4),
                        bottomLeft: Radius.circular(4),
                      ),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Avatar
                        Center(
                          child: Container(
                            width: 80, height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                  color: Colors.white, width: 3),
                            ),
                            child: Center(
                              child: Text(
                                _initials(info.fullName),
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: accent,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: Text(
                            info.fullName.isEmpty ? 'Your Name' : info.fullName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Contact
                        _sideLabel('CONTACT'),
                        if (info.email.isNotEmpty)
                          _sideItem(Icons.email_outlined, info.email),
                        if (info.phone.isNotEmpty)
                          _sideItem(Icons.phone_outlined, info.phone),
                        if (info.address.isNotEmpty)
                          _sideItem(Icons.location_on_outlined, info.address),
                        const SizedBox(height: 20),

                        // Skills
                        if (resume.skills.isNotEmpty) ...[
                          _sideLabel('SKILLS'),
                          ...resume.skills.map((s) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(children: [
                              Container(
                                width: 6, height: 6,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(s,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 12)),
                              ),
                            ]),
                          )),
                          const SizedBox(height: 20),
                        ],

                        // Education
                        if (resume.education.isNotEmpty) ...[
                          _sideLabel('EDUCATION'),
                          ...resume.education.map((e) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(e.degree,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12)),
                                const SizedBox(height: 2),
                                Text(e.institution,
                                    style: TextStyle(
                                        color: Colors.white.withOpacity(0.8),
                                        fontSize: 11)),
                                const SizedBox(height: 2),
                                Text(
                                  '${e.startYear} – ${e.endYear}'
                                  '${e.gpa.isNotEmpty ? "\nGPA: ${e.gpa}" : ""}',
                                  style: TextStyle(
                                      color: Colors.white.withOpacity(0.65),
                                      fontSize: 10),
                                ),
                              ],
                            ),
                          )),
                        ],
                      ],
                    ),
                  ),

                  // ════════ RIGHT MAIN COLUMN ═══════════════════════
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // CV label
                          Text('CURRICULUM VITAE',
                              style: TextStyle(
                                  fontSize: 9,
                                  letterSpacing: 3,
                                  color: Colors.grey[400],
                                  fontWeight: FontWeight.w500)),
                          Divider(color: Colors.grey[200], height: 16),
                          const SizedBox(height: 8),

                          // Summary
                          if ((info.summary ?? '').isNotEmpty) ...[
                            _mainLabel('PROFESSIONAL SUMMARY', accent),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: accent.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                info.summary!,
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                    height: 1.6,
                                    color: Color(0xFF444444)),
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],

                          // Experience
                          if (resume.experience.isNotEmpty) ...[
                            _mainLabel('WORK EXPERIENCE', accent),
                            ...resume.experience.map((e) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(e.jobTitle,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13)),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: accent,
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          '${e.startDate} – ${e.endDate}',
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(e.company,
                                      style: TextStyle(
                                          color: accent,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 12)),
                                  const SizedBox(height: 6),
                                  ...e.description
                                      .split('\n')
                                      .where((l) => l.trim().isNotEmpty)
                                      .map((line) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 4),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text('▸  ',
                                                style: TextStyle(
                                                    color: accent,
                                                    fontSize: 11)),
                                            Expanded(
                                              child: Text(line.trim(),
                                                  style: const TextStyle(
                                                      fontSize: 11.5,
                                                      height: 1.5,
                                                      color: Color(
                                                          0xFF444444))),
                                            ),
                                          ],
                                        ),
                                      )),
                                ],
                              ),
                            )),
                            const SizedBox(height: 4),
                          ],

                          // Projects
                          if (resume.projects.isNotEmpty) ...[
                            _mainLabel('PROJECTS', accent),
                            ...resume.projects.map((p) => Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Expanded(
                                      child: Text(p.title,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13)),
                                    ),
                                    if (p.technologies.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                              color: accent, width: 1),
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                        child: Text(p.technologies,
                                            style: TextStyle(
                                                color: accent,
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w500)),
                                      ),
                                  ]),
                                  const SizedBox(height: 6),
                                  ...p.description
                                      .split('\n')
                                      .where((l) => l.trim().isNotEmpty)
                                      .map((line) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 4),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text('▸  ',
                                                style: TextStyle(
                                                    color: accent,
                                                    fontSize: 11)),
                                            Expanded(
                                              child: Text(line.trim(),
                                                  style: const TextStyle(
                                                      fontSize: 11.5,
                                                      height: 1.5,
                                                      color: Color(
                                                          0xFF444444))),
                                            ),
                                          ],
                                        ),
                                      )),
                                ],
                              ),
                            )),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── UI helpers ─────────────────────────────────────────────────

  Widget _sideLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text,
              style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5)),
          Container(height: 1,
              color: Colors.white30,
              margin: const EdgeInsets.only(top: 4, bottom: 2)),
        ],
      ),
    );
  }

  Widget _sideItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: Colors.white70, size: 13),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text,
              style: const TextStyle(color: Colors.white, fontSize: 11)),
        ),
      ]),
    );
  }

  Widget _mainLabel(String text, Color accent) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
                width: 4, height: 16,
                color: accent,
                margin: const EdgeInsets.only(right: 8)),
            Text(text,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 1.2,
                    color: Color(0xFF1A1A2E))),
          ]),
          Divider(color: Colors.grey[200], height: 12),
        ],
      ),
    );
  }

  String _initials(String name) {
    if (name.trim().isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
  }
}
