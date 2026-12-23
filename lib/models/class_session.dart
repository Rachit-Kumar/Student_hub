class ClassSession {
  const ClassSession({
    required this.id,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.courseCode,
    required this.subject,
    required this.room,
    required this.instructor,
    this.isLab = false,
  });

  final String id;

  /// ISO weekday: 1 = Monday ... 7 = Sunday.
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final String courseCode;
  final String subject;
  final String room;
  final String instructor;
  final bool isLab;

  ClassSession copyWith({
    String? id,
    int? dayOfWeek,
    String? startTime,
    String? endTime,
    String? courseCode,
    String? subject,
    String? room,
    String? instructor,
    bool? isLab,
  }) {
    return ClassSession(
      id: id ?? this.id,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      courseCode: courseCode ?? this.courseCode,
      subject: subject ?? this.subject,
      room: room ?? this.room,
      instructor: instructor ?? this.instructor,
      isLab: isLab ?? this.isLab,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'dayOfWeek': dayOfWeek,
        'startTime': startTime,
        'endTime': endTime,
        'courseCode': courseCode,
        'subject': subject,
        'room': room,
        'instructor': instructor,
        'isLab': isLab,
      };

  factory ClassSession.fromJson(Map<String, dynamic> json) {
    final day = (json['dayOfWeek'] as num?)?.toInt() ?? DateTime.monday;
    return ClassSession(
      id: json['id'] as String? ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      dayOfWeek: day.clamp(DateTime.monday, DateTime.sunday),
      startTime: json['startTime'] as String? ?? '09:00',
      endTime: json['endTime'] as String? ?? '09:50',
      courseCode: json['courseCode'] as String? ?? 'GEN',
      subject: json['subject'] as String? ?? 'Class',
      room: json['room'] as String? ?? 'TBD',
      instructor: json['instructor'] as String? ?? 'Faculty',
      isLab: json['isLab'] as bool? ?? false,
    );
  }
}

const List<String> commonSubjects = [
  'Data Structures',
  'Database Systems',
  'Operating Systems',
  'Computer Networks',
  'Software Engineering',
  'Mobile App Dev',
];

const List<ClassSession> predefinedTimetable = [
  // Monday
  ClassSession(
    id: 'cls-mon-1',
    dayOfWeek: DateTime.monday,
    startTime: '09:00',
    endTime: '09:50',
    courseCode: 'CS301',
    subject: 'Data Structures',
    room: 'Block A · 204',
    instructor: 'Dr. R. Subramanian',
  ),
  ClassSession(
    id: 'cls-mon-2',
    dayOfWeek: DateTime.monday,
    startTime: '10:00',
    endTime: '10:50',
    courseCode: 'CS302',
    subject: 'Database Systems',
    room: 'Block A · 204',
    instructor: 'Prof. M. Kavitha',
  ),
  ClassSession(
    id: 'cls-mon-3',
    dayOfWeek: DateTime.monday,
    startTime: '11:15',
    endTime: '12:05',
    courseCode: 'CS303',
    subject: 'Operating Systems',
    room: 'Block B · 108',
    instructor: 'Dr. S. Prakash',
  ),
  ClassSession(
    id: 'cls-mon-4',
    dayOfWeek: DateTime.monday,
    startTime: '14:00',
    endTime: '16:00',
    courseCode: 'CS306L',
    subject: 'Mobile App Dev Lab',
    room: 'Computing Lab 2',
    instructor: 'Prof. N. Divya',
    isLab: true,
  ),

  // Tuesday
  ClassSession(
    id: 'cls-tue-1',
    dayOfWeek: DateTime.tuesday,
    startTime: '09:00',
    endTime: '09:50',
    courseCode: 'CS304',
    subject: 'Computer Networks',
    room: 'Block B · 108',
    instructor: 'Dr. A. Menon',
  ),
  ClassSession(
    id: 'cls-tue-2',
    dayOfWeek: DateTime.tuesday,
    startTime: '10:00',
    endTime: '10:50',
    courseCode: 'CS305',
    subject: 'Software Engineering',
    room: 'Block A · 204',
    instructor: 'Prof. K. Lavanya',
  ),
  ClassSession(
    id: 'cls-tue-3',
    dayOfWeek: DateTime.tuesday,
    startTime: '11:15',
    endTime: '12:05',
    courseCode: 'CS301',
    subject: 'Data Structures',
    room: 'Block A · 204',
    instructor: 'Dr. R. Subramanian',
  ),
  ClassSession(
    id: 'cls-tue-4',
    dayOfWeek: DateTime.tuesday,
    startTime: '14:00',
    endTime: '15:40',
    courseCode: 'CS302L',
    subject: 'DBMS SQL Lab',
    room: 'Database Lab 1',
    instructor: 'Prof. M. Kavitha',
    isLab: true,
  ),

  // Wednesday
  ClassSession(
    id: 'cls-wed-1',
    dayOfWeek: DateTime.wednesday,
    startTime: '09:00',
    endTime: '09:50',
    courseCode: 'CS303',
    subject: 'Operating Systems',
    room: 'Block B · 108',
    instructor: 'Dr. S. Prakash',
  ),
  ClassSession(
    id: 'cls-wed-2',
    dayOfWeek: DateTime.wednesday,
    startTime: '10:00',
    endTime: '10:50',
    courseCode: 'CS306',
    subject: 'Mobile App Dev',
    room: 'Block C · 302',
    instructor: 'Prof. N. Divya',
  ),
  ClassSession(
    id: 'cls-wed-3',
    dayOfWeek: DateTime.wednesday,
    startTime: '11:15',
    endTime: '12:05',
    courseCode: 'CS302',
    subject: 'Database Systems',
    room: 'Block A · 204',
    instructor: 'Prof. M. Kavitha',
  ),
  ClassSession(
    id: 'cls-wed-4',
    dayOfWeek: DateTime.wednesday,
    startTime: '14:00',
    endTime: '14:50',
    courseCode: 'CS304',
    subject: 'Computer Networks',
    room: 'Block B · 108',
    instructor: 'Dr. A. Menon',
  ),

  // Thursday
  ClassSession(
    id: 'cls-thu-1',
    dayOfWeek: DateTime.thursday,
    startTime: '09:00',
    endTime: '09:50',
    courseCode: 'CS305',
    subject: 'Software Engineering',
    room: 'Block A · 204',
    instructor: 'Prof. K. Lavanya',
  ),
  ClassSession(
    id: 'cls-thu-2',
    dayOfWeek: DateTime.thursday,
    startTime: '10:00',
    endTime: '10:50',
    courseCode: 'CS301',
    subject: 'Data Structures',
    room: 'Block A · 204',
    instructor: 'Dr. R. Subramanian',
  ),
  ClassSession(
    id: 'cls-thu-3',
    dayOfWeek: DateTime.thursday,
    startTime: '11:15',
    endTime: '12:05',
    courseCode: 'CS306',
    subject: 'Mobile App Dev',
    room: 'Block C · 302',
    instructor: 'Prof. N. Divya',
  ),
  ClassSession(
    id: 'cls-thu-4',
    dayOfWeek: DateTime.thursday,
    startTime: '14:00',
    endTime: '16:00',
    courseCode: 'CS304L',
    subject: 'Networks Lab',
    room: 'Networks Lab',
    instructor: 'Dr. A. Menon',
    isLab: true,
  ),

  // Friday
  ClassSession(
    id: 'cls-fri-1',
    dayOfWeek: DateTime.friday,
    startTime: '09:00',
    endTime: '09:50',
    courseCode: 'CS302',
    subject: 'Database Systems',
    room: 'Block A · 204',
    instructor: 'Prof. M. Kavitha',
  ),
  ClassSession(
    id: 'cls-fri-2',
    dayOfWeek: DateTime.friday,
    startTime: '10:00',
    endTime: '10:50',
    courseCode: 'CS303',
    subject: 'Operating Systems',
    room: 'Block B · 108',
    instructor: 'Dr. S. Prakash',
  ),
  ClassSession(
    id: 'cls-fri-3',
    dayOfWeek: DateTime.friday,
    startTime: '11:15',
    endTime: '12:05',
    courseCode: 'CS304',
    subject: 'Computer Networks',
    room: 'Block B · 108',
    instructor: 'Dr. A. Menon',
  ),
  ClassSession(
    id: 'cls-fri-4',
    dayOfWeek: DateTime.friday,
    startTime: '14:00',
    endTime: '14:50',
    courseCode: 'CS305',
    subject: 'Software Engineering',
    room: 'Block A · 204',
    instructor: 'Prof. K. Lavanya',
  ),

  // Saturday (half day)
  ClassSession(
    id: 'cls-sat-1',
    dayOfWeek: DateTime.saturday,
    startTime: '09:30',
    endTime: '10:20',
    courseCode: 'CS306',
    subject: 'Mobile App Dev',
    room: 'Block C · 302',
    instructor: 'Prof. N. Divya',
  ),
  ClassSession(
    id: 'cls-sat-2',
    dayOfWeek: DateTime.saturday,
    startTime: '10:30',
    endTime: '11:20',
    courseCode: 'CS399',
    subject: 'Project Seminar',
    room: 'Seminar Hall',
    instructor: 'Department Faculty',
  ),
];

List<ClassSession> classesForDay(List<ClassSession> all, int dayOfWeek) {
  final list = all.where((c) => c.dayOfWeek == dayOfWeek).toList()
    ..sort((a, b) => a.startTime.compareTo(b.startTime));
  return list;
}
