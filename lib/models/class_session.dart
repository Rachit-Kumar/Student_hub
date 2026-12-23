class ClassSession {
  const ClassSession({
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.courseCode,
    required this.subject,
    required this.room,
    required this.instructor,
    this.isLab = false,
  });

  /// ISO weekday: 1 = Monday ... 7 = Sunday.
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final String courseCode;
  final String subject;
  final String room;
  final String instructor;
  final bool isLab;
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
    dayOfWeek: DateTime.monday,
    startTime: '09:00',
    endTime: '09:50',
    courseCode: 'CS301',
    subject: 'Data Structures',
    room: 'Block A · 204',
    instructor: 'Dr. R. Subramanian',
  ),
  ClassSession(
    dayOfWeek: DateTime.monday,
    startTime: '10:00',
    endTime: '10:50',
    courseCode: 'CS302',
    subject: 'Database Systems',
    room: 'Block A · 204',
    instructor: 'Prof. M. Kavitha',
  ),
  ClassSession(
    dayOfWeek: DateTime.monday,
    startTime: '11:15',
    endTime: '12:05',
    courseCode: 'CS303',
    subject: 'Operating Systems',
    room: 'Block B · 108',
    instructor: 'Dr. S. Prakash',
  ),
  ClassSession(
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
    dayOfWeek: DateTime.tuesday,
    startTime: '09:00',
    endTime: '09:50',
    courseCode: 'CS304',
    subject: 'Computer Networks',
    room: 'Block B · 108',
    instructor: 'Dr. A. Menon',
  ),
  ClassSession(
    dayOfWeek: DateTime.tuesday,
    startTime: '10:00',
    endTime: '10:50',
    courseCode: 'CS305',
    subject: 'Software Engineering',
    room: 'Block A · 204',
    instructor: 'Prof. K. Lavanya',
  ),
  ClassSession(
    dayOfWeek: DateTime.tuesday,
    startTime: '11:15',
    endTime: '12:05',
    courseCode: 'CS301',
    subject: 'Data Structures',
    room: 'Block A · 204',
    instructor: 'Dr. R. Subramanian',
  ),
  ClassSession(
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
    dayOfWeek: DateTime.wednesday,
    startTime: '09:00',
    endTime: '09:50',
    courseCode: 'CS303',
    subject: 'Operating Systems',
    room: 'Block B · 108',
    instructor: 'Dr. S. Prakash',
  ),
  ClassSession(
    dayOfWeek: DateTime.wednesday,
    startTime: '10:00',
    endTime: '10:50',
    courseCode: 'CS306',
    subject: 'Mobile App Dev',
    room: 'Block C · 302',
    instructor: 'Prof. N. Divya',
  ),
  ClassSession(
    dayOfWeek: DateTime.wednesday,
    startTime: '11:15',
    endTime: '12:05',
    courseCode: 'CS302',
    subject: 'Database Systems',
    room: 'Block A · 204',
    instructor: 'Prof. M. Kavitha',
  ),
  ClassSession(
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
    dayOfWeek: DateTime.thursday,
    startTime: '09:00',
    endTime: '09:50',
    courseCode: 'CS305',
    subject: 'Software Engineering',
    room: 'Block A · 204',
    instructor: 'Prof. K. Lavanya',
  ),
  ClassSession(
    dayOfWeek: DateTime.thursday,
    startTime: '10:00',
    endTime: '10:50',
    courseCode: 'CS301',
    subject: 'Data Structures',
    room: 'Block A · 204',
    instructor: 'Dr. R. Subramanian',
  ),
  ClassSession(
    dayOfWeek: DateTime.thursday,
    startTime: '11:15',
    endTime: '12:05',
    courseCode: 'CS306',
    subject: 'Mobile App Dev',
    room: 'Block C · 302',
    instructor: 'Prof. N. Divya',
  ),
  ClassSession(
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
    dayOfWeek: DateTime.friday,
    startTime: '09:00',
    endTime: '09:50',
    courseCode: 'CS302',
    subject: 'Database Systems',
    room: 'Block A · 204',
    instructor: 'Prof. M. Kavitha',
  ),
  ClassSession(
    dayOfWeek: DateTime.friday,
    startTime: '10:00',
    endTime: '10:50',
    courseCode: 'CS303',
    subject: 'Operating Systems',
    room: 'Block B · 108',
    instructor: 'Dr. S. Prakash',
  ),
  ClassSession(
    dayOfWeek: DateTime.friday,
    startTime: '11:15',
    endTime: '12:05',
    courseCode: 'CS304',
    subject: 'Computer Networks',
    room: 'Block B · 108',
    instructor: 'Dr. A. Menon',
  ),
  ClassSession(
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
    dayOfWeek: DateTime.saturday,
    startTime: '09:30',
    endTime: '10:20',
    courseCode: 'CS306',
    subject: 'Mobile App Dev',
    room: 'Block C · 302',
    instructor: 'Prof. N. Divya',
  ),
  ClassSession(
    dayOfWeek: DateTime.saturday,
    startTime: '10:30',
    endTime: '11:20',
    courseCode: 'CS399',
    subject: 'Project Seminar',
    room: 'Seminar Hall',
    instructor: 'Department Faculty',
  ),
];

List<ClassSession> classesForDay(int dayOfWeek) {
  return predefinedTimetable.where((c) => c.dayOfWeek == dayOfWeek).toList();
}
