// lib/services/pdf_service.dart
//
// Professional two-column resume PDF generator.
// Left sidebar  → contact, skills, education
// Right column  → summary, experience, projects
// Works on Android, iOS, Windows, macOS, Linux.
// On Web → triggers browser print/download dialog.

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import '../models/resume_model.dart';

class PdfService {
  // ── Public entry-points ────────────────────────────────────────

  /// Generates bytes, saves to disk (mobile/desktop) OR triggers
  /// browser download (web), then returns the raw bytes.
  Future<Uint8List> downloadResume(ResumeModel resume) async {
    final bytes = await _buildPdfBytes(resume);

    if (kIsWeb) {
      // On web: use Printing to trigger browser save dialog
      await Printing.sharePdf(
        bytes: bytes,
        filename: _filename(resume),
      );
    } else {
      // On native: save to downloads / documents folder
      final file = await _saveToDevice(bytes, resume);
      // Also trigger share sheet so user can open / move the file
      await Printing.sharePdf(bytes: bytes, filename: _filename(resume));
    }
    return bytes;
  }

  /// Opens system share sheet with the PDF.
  Future<void> shareResume(ResumeModel resume) async {
    final bytes = await _buildPdfBytes(resume);
    await Printing.sharePdf(bytes: bytes, filename: _filename(resume));
  }

  /// Saves PDF silently to device and returns the [File].
  Future<File> generateResume(ResumeModel resume) async {
    final bytes = await _buildPdfBytes(resume);
    return _saveToDevice(bytes, resume);
  }

  // ── Core builder ───────────────────────────────────────────────

  Future<Uint8List> _buildPdfBytes(ResumeModel resume) async {
    final pdf    = pw.Document(compress: true);
    final accent = PdfColor.fromHex(resume.primaryColor);

    // Fonts
    final regular  = await PdfGoogleFonts.poppinsRegular();
    final bold     = await PdfGoogleFonts.poppinsBold();
    final semiBold = await PdfGoogleFonts.poppinsMedium();
    final italic   = await PdfGoogleFonts.poppinsItalic();

    final info = resume.personalInfo;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        theme: pw.ThemeData.withFont(
          base: regular, bold: bold,
        ),
        build: (ctx) => [
          // ── Full-page two-column layout ───────────────────────
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [

                // ══════════════ LEFT SIDEBAR ═══════════════════
                pw.Container(
                  width: 185,
                  color: accent,
                  padding: const pw.EdgeInsets.all(20),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [

                      // ── Avatar circle ────────────────────────
                      pw.Center(
                        child: pw.Container(
                          width: 80, height: 80,
                          decoration: pw.BoxDecoration(
                            shape: pw.BoxShape.circle,
                            color: PdfColors.white,
                            border: pw.Border.all(
                                color: PdfColors.white, width: 3),
                          ),
                          child: pw.Center(
                            child: pw.Text(
                              _initials(info.fullName),
                              style: pw.TextStyle(
                                font: bold,
                                fontSize: 28,
                                color: accent,
                              ),
                            ),
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 14),

                      // ── Name ─────────────────────────────────
                      pw.Center(
                        child: pw.Text(
                          info.fullName.isEmpty ? 'Your Name' : info.fullName,
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                            font: bold, fontSize: 14,
                            color: PdfColors.white,
                          ),
                        ),
                      ),
                      pw.SizedBox(height: 18),

                      // ── Contact section ───────────────────────
                      _sidebarSection('CONTACT', bold),
                      if (info.email.isNotEmpty)
                        _sidebarItem('✉', info.email, regular),
                      if (info.phone.isNotEmpty)
                        _sidebarItem('☎', info.phone, regular),
                      if (info.address.isNotEmpty)
                        _sidebarItem('⌂', info.address, regular),

                      pw.SizedBox(height: 16),

                      // ── Skills section ────────────────────────
                      if (resume.skills.isNotEmpty) ...[
                        _sidebarSection('SKILLS', bold),
                        ...resume.skills.map((s) => _skillItem(s, regular, accent)),
                        pw.SizedBox(height: 16),
                      ],

                      // ── Education section ─────────────────────
                      if (resume.education.isNotEmpty) ...[
                        _sidebarSection('EDUCATION', bold),
                        ...resume.education.map((e) =>
                          _educationItem(e, regular, bold, semiBold)),
                      ],
                    ],
                  ),
                ),

                // ══════════════ RIGHT MAIN COLUMN ══════════════
                pw.Expanded(
                  child: pw.Container(
                    color: PdfColors.white,
                    padding: const pw.EdgeInsets.fromLTRB(24, 28, 24, 24),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [

                        // ── Page title strip ──────────────────
                        pw.Container(
                          width: double.infinity,
                          padding: const pw.EdgeInsets.only(bottom: 10),
                          decoration: const pw.BoxDecoration(
                            border: pw.Border(
                              bottom: pw.BorderSide(
                                  color: PdfColors.grey300, width: 1),
                            ),
                          ),
                          child: pw.Text(
                            'CURRICULUM VITAE',
                            style: pw.TextStyle(
                              font: semiBold,
                              fontSize: 9,
                              letterSpacing: 3,
                              color: PdfColors.grey500,
                            ),
                          ),
                        ),
                        pw.SizedBox(height: 16),

                        // ── Professional Summary ───────────────
                        if ((info.summary ?? '').isNotEmpty) ...[
                          _mainSection('PROFESSIONAL SUMMARY', accent, bold),
                          pw.Container(
                            padding: const pw.EdgeInsets.all(10),
                            decoration: pw.BoxDecoration(
                              color: PdfColor.fromHex(
                                  resume.primaryColor).shade(0.95),
                              borderRadius: pw.BorderRadius.circular(6),
                            ),
                            child: pw.Text(
                              info.summary!,
                              style: pw.TextStyle(
                                font: italic,
                                fontSize: 9.5,
                                lineSpacing: 4,
                                color: PdfColors.grey800,
                              ),
                            ),
                          ),
                          pw.SizedBox(height: 18),
                        ],

                        // ── Work Experience ────────────────────
                        if (resume.experience.isNotEmpty) ...[
                          _mainSection('WORK EXPERIENCE', accent, bold),
                          ...resume.experience.map((e) =>
                            _experienceItem(e, regular, bold, semiBold, italic, accent)),
                          pw.SizedBox(height: 10),
                        ],

                        // ── Projects ──────────────────────────
                        if (resume.projects.isNotEmpty) ...[
                          _mainSection('PROJECTS', accent, bold),
                          ...resume.projects.map((p) =>
                            _projectItem(p, regular, bold, semiBold, italic, accent)),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );

    return pdf.save();
  }

  // ── Sidebar helpers ────────────────────────────────────────────

  pw.Widget _sidebarSection(String title, pw.Font bold) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title,
            style: pw.TextStyle(
                font: bold, fontSize: 8,
                letterSpacing: 1.5,
                color: const PdfColor(1, 1, 1, 0.7))),
        pw.Container(height: 1, color: const PdfColor(1, 1, 1, 0.38),
            margin: const pw.EdgeInsets.symmetric(vertical: 5)),
      ],
    );
  }

  pw.Widget _sidebarItem(String bullet, String text, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 6),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('$bullet  ',
              style: pw.TextStyle(font: font, fontSize: 9,
                  color: const PdfColor(1, 1, 1, 0.7))),
          pw.Expanded(
            child: pw.Text(text,
                style: pw.TextStyle(font: font, fontSize: 8.5,
                    color: PdfColors.white,
                    lineSpacing: 2)),
          ),
        ],
      ),
    );
  }

  pw.Widget _skillItem(String skill, pw.Font font, PdfColor accent) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Row(children: [
        pw.Container(
          width: 6, height: 6,
          decoration: const pw.BoxDecoration(
            color: PdfColors.white,
            shape: pw.BoxShape.circle,
          ),
        ),
        pw.SizedBox(width: 7),
        pw.Expanded(
          child: pw.Text(skill,
              style: pw.TextStyle(
                  font: font, fontSize: 9, color: PdfColors.white)),
        ),
      ]),
    );
  }

  pw.Widget _educationItem(EducationEntry e, pw.Font font,
      pw.Font bold, pw.Font semi) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 12),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(e.degree,
              style: pw.TextStyle(font: bold, fontSize: 9,
                  color: PdfColors.white)),
          pw.SizedBox(height: 2),
          pw.Text(e.institution,
              style: pw.TextStyle(font: font, fontSize: 8.5,
                  color: const PdfColor(1, 1, 1, 0.7))),
          pw.SizedBox(height: 2),
          pw.Text('${e.startYear} – ${e.endYear}'
              '${e.gpa.isNotEmpty ? "  |  GPA: ${e.gpa}" : ""}',
              style: pw.TextStyle(font: font, fontSize: 8,
                  color: const PdfColor(1, 1, 1, 0.54))),
        ],
      ),
    );
  }

  // ── Main column helpers ────────────────────────────────────────

  pw.Widget _mainSection(String title, PdfColor accent, pw.Font bold) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(children: [
            pw.Container(width: 4, height: 14,
                color: accent,
                margin: const pw.EdgeInsets.only(right: 8)),
            pw.Text(title,
                style: pw.TextStyle(
                    font: bold, fontSize: 10,
                    letterSpacing: 1.2,
                    color: PdfColors.grey900)),
          ]),
          pw.Container(height: 1,
              color: PdfColors.grey200,
              margin: const pw.EdgeInsets.only(top: 5, bottom: 2)),
        ],
      ),
    );
  }

  pw.Widget _experienceItem(
      ExperienceEntry e,
      pw.Font font, pw.Font bold, pw.Font semi, pw.Font italic,
      PdfColor accent) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 14),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Title row
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Expanded(
                child: pw.Text(e.jobTitle,
                    style: pw.TextStyle(
                        font: bold, fontSize: 11, color: PdfColors.grey900)),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                    horizontal: 7, vertical: 2),
                decoration: pw.BoxDecoration(
                  color: accent.shade(0.9),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Text('${e.startDate} – ${e.endDate}',
                    style: pw.TextStyle(
                        font: semi, fontSize: 7.5,
                        color: PdfColors.white)),
              ),
            ],
          ),
          pw.SizedBox(height: 3),
          // Company
          pw.Text(e.company,
              style: pw.TextStyle(
                  font: semi, fontSize: 9.5, color: accent)),
          pw.SizedBox(height: 5),
          // Description — split by newline into bullets
          if (e.description.isNotEmpty)
            ...e.description.split('\n')
                .where((l) => l.trim().isNotEmpty)
                .map((line) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 3),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('▸  ',
                          style: pw.TextStyle(
                              font: font, fontSize: 8.5, color: accent)),
                      pw.Expanded(
                        child: pw.Text(line.trim(),
                            style: pw.TextStyle(
                                font: font, fontSize: 9,
                                lineSpacing: 2,
                                color: PdfColors.grey800)),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  pw.Widget _projectItem(
      ProjectEntry p,
      pw.Font font, pw.Font bold, pw.Font semi, pw.Font italic,
      PdfColor accent) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 14),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // Project name + tag
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Expanded(
                child: pw.Text(p.title,
                    style: pw.TextStyle(
                        font: bold, fontSize: 11,
                        color: PdfColors.grey900)),
              ),
              if (p.technologies.isNotEmpty)
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                      horizontal: 7, vertical: 2),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: accent, width: 0.8),
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Text(p.technologies,
                      style: pw.TextStyle(
                          font: semi, fontSize: 7,
                          color: accent)),
                ),
            ],
          ),
          pw.SizedBox(height: 5),
          // Description bullets
          if (p.description.isNotEmpty)
            ...p.description.split('\n')
                .where((l) => l.trim().isNotEmpty)
                .map((line) => pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 3),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('▸  ',
                          style: pw.TextStyle(
                              font: font, fontSize: 8.5, color: accent)),
                      pw.Expanded(
                        child: pw.Text(line.trim(),
                            style: pw.TextStyle(
                                font: font, fontSize: 9,
                                lineSpacing: 2,
                                color: PdfColors.grey800)),
                      ),
                    ],
                  ),
                )),
        ],
      ),
    );
  }

  // ── Utilities ──────────────────────────────────────────────────

  String _initials(String name) {
    if (name.trim().isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[parts.length - 1][0]).toUpperCase();
  }

  String _filename(ResumeModel resume) {
    final name = resume.personalInfo.fullName.trim().isEmpty
        ? 'Resume'
        : resume.personalInfo.fullName.trim().replaceAll(' ', '_');
    return '${name}_Resume.pdf';
  }

  Future<File> _saveToDevice(Uint8List bytes, ResumeModel resume) async {
    Directory dir;
    try {
      // Try downloads first on Android
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        dir = Directory('/storage/emulated/0/Download');
        if (!await dir.exists()) dir = await getApplicationDocumentsDirectory();
      } else {
        dir = await getApplicationDocumentsDirectory();
      }
    } catch (_) {
      dir = await getApplicationDocumentsDirectory();
    }
    final file = File('${dir.path}/${_filename(resume)}');
    await file.writeAsBytes(bytes);
    return file;
  }
}
