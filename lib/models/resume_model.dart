// lib/models/resume_model.dart

class PersonalInfo {
  String fullName;
  String phone;
  String email;
  String address;
  String? profilePhotoPath;
  String? summary;

  PersonalInfo({
    this.fullName = '',
    this.phone = '',
    this.email = '',
    this.address = '',
    this.profilePhotoPath,
    this.summary = '',
  });

  Map<String, dynamic> toMap() => {
        'fullName': fullName,
        'phone': phone,
        'email': email,
        'address': address,
        'profilePhotoPath': profilePhotoPath,
        'summary': summary,
      };

  factory PersonalInfo.fromMap(Map<String, dynamic> m) => PersonalInfo(
        fullName: m['fullName'] ?? '',
        phone: m['phone'] ?? '',
        email: m['email'] ?? '',
        address: m['address'] ?? '',
        profilePhotoPath: m['profilePhotoPath'],
        summary: m['summary'] ?? '',
      );
}

class EducationEntry {
  String id;
  String degree;
  String institution;
  String startYear;
  String endYear;
  String gpa;

  EducationEntry({
    required this.id,
    this.degree = '',
    this.institution = '',
    this.startYear = '',
    this.endYear = '',
    this.gpa = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'degree': degree,
        'institution': institution,
        'startYear': startYear,
        'endYear': endYear,
        'gpa': gpa,
      };

  factory EducationEntry.fromMap(Map<String, dynamic> m) => EducationEntry(
        id: m['id'] ?? '',
        degree: m['degree'] ?? '',
        institution: m['institution'] ?? '',
        startYear: m['startYear'] ?? '',
        endYear: m['endYear'] ?? '',
        gpa: m['gpa'] ?? '',
      );
}

class ExperienceEntry {
  String id;
  String jobTitle;
  String company;
  String startDate;
  String endDate;
  String description;

  ExperienceEntry({
    required this.id,
    this.jobTitle = '',
    this.company = '',
    this.startDate = '',
    this.endDate = '',
    this.description = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'jobTitle': jobTitle,
        'company': company,
        'startDate': startDate,
        'endDate': endDate,
        'description': description,
      };

  factory ExperienceEntry.fromMap(Map<String, dynamic> m) => ExperienceEntry(
        id: m['id'] ?? '',
        jobTitle: m['jobTitle'] ?? '',
        company: m['company'] ?? '',
        startDate: m['startDate'] ?? '',
        endDate: m['endDate'] ?? '',
        description: m['description'] ?? '',
      );
}

class ProjectEntry {
  String id;
  String title;
  String description;
  String technologies;

  ProjectEntry({
    required this.id,
    this.title = '',
    this.description = '',
    this.technologies = '',
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'technologies': technologies,
      };

  factory ProjectEntry.fromMap(Map<String, dynamic> m) => ProjectEntry(
        id: m['id'] ?? '',
        title: m['title'] ?? '',
        description: m['description'] ?? '',
        technologies: m['technologies'] ?? '',
      );
}

class ResumeModel {
  String id;
  PersonalInfo personalInfo;
  List<EducationEntry> education;
  List<ExperienceEntry> experience;
  List<ProjectEntry> projects;
  List<String> skills;
  String templateId;
  String primaryColor;
  String fontFamily;
  DateTime lastUpdated;

  ResumeModel({
    required this.id,
    PersonalInfo? personalInfo,
    List<EducationEntry>? education,
    List<ExperienceEntry>? experience,
    List<ProjectEntry>? projects,
    List<String>? skills,
    this.templateId = 'template_1',
    this.primaryColor = '6C63FF',
    this.fontFamily = 'Poppins',
    DateTime? lastUpdated,
  })  : personalInfo = personalInfo ?? PersonalInfo(),
        education = education ?? [],
        experience = experience ?? [],
        projects = projects ?? [],
        skills = skills ?? [],
        lastUpdated = lastUpdated ?? DateTime.now();

  Map<String, dynamic> toMap() => {
        'id': id,
        'personalInfo': personalInfo.toMap(),
        'education': education.map((e) => e.toMap()).toList(),
        'experience': experience.map((e) => e.toMap()).toList(),
        'projects': projects.map((e) => e.toMap()).toList(),
        'skills': skills,
        'templateId': templateId,
        'primaryColor': primaryColor,
        'fontFamily': fontFamily,
        'lastUpdated': lastUpdated.toIso8601String(),
      };

  factory ResumeModel.fromMap(Map<String, dynamic> m) => ResumeModel(
        id: m['id'] ?? '',
        personalInfo: PersonalInfo.fromMap(m['personalInfo'] ?? {}),
        education: (m['education'] as List<dynamic>? ?? [])
            .map((e) => EducationEntry.fromMap(e))
            .toList(),
        experience: (m['experience'] as List<dynamic>? ?? [])
            .map((e) => ExperienceEntry.fromMap(e))
            .toList(),
        projects: (m['projects'] as List<dynamic>? ?? [])
            .map((e) => ProjectEntry.fromMap(e))
            .toList(),
        skills: List<String>.from(m['skills'] ?? []),
        templateId: m['templateId'] ?? 'template_1',
        primaryColor: m['primaryColor'] ?? '6C63FF',
        fontFamily: m['fontFamily'] ?? 'Poppins',
        lastUpdated: DateTime.tryParse(m['lastUpdated'] ?? '') ?? DateTime.now(),
      );
}
