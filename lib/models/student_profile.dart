class StudentProfile {
  const StudentProfile({
    required this.name,
    required this.registerNumber,
    required this.department,
    required this.yearOfStudy,
  });

  final String name;
  final String registerNumber;
  final String department;
  final String yearOfStudy;

  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty || parts.first.isEmpty ? 'Student' : parts.first;
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'ST';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'registerNumber': registerNumber,
        'department': department,
        'yearOfStudy': yearOfStudy,
      };

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      name: json['name'] as String? ?? defaultProfile.name,
      registerNumber:
          json['registerNumber'] as String? ?? defaultProfile.registerNumber,
      department: json['department'] as String? ?? defaultProfile.department,
      yearOfStudy: json['yearOfStudy'] as String? ?? defaultProfile.yearOfStudy,
    );
  }

  static const defaultProfile = StudentProfile(
    name: 'Ananya Krishnan',
    registerNumber: '23CSE1042',
    department: 'Computer Science & Engineering',
    yearOfStudy: '3rd Year',
  );
}
