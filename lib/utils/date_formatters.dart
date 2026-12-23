const List<String> _monthsShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const List<String> _weekdaysFull = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
];

const List<String> _weekdaysShort = [
  'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
];

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String weekdayFull(int weekday) => _weekdaysFull[(weekday - 1).clamp(0, 6)];

String weekdayShort(int weekday) => _weekdaysShort[(weekday - 1).clamp(0, 6)];

String formatFullDate(DateTime date) =>
    '${weekdayFull(date.weekday)}, ${date.day} ${_monthsShort[date.month - 1]} ${date.year}';

String formatShortDate(DateTime date) =>
    '${date.day} ${_monthsShort[date.month - 1]}';

String formatTime12h(DateTime dateTime) {
  final hour24 = dateTime.hour;
  final period = hour24 >= 12 ? 'PM' : 'AM';
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  final minute = dateTime.minute.toString().padLeft(2, '0');
  return '$hour12:$minute $period';
}

String formatDateTimeShort(DateTime dateTime, {DateTime? now}) {
  final dayLabel = formatRelativeDue(dateTime, now: now);
  return '$dayLabel, ${formatTime12h(dateTime)}';
}

String formatRelativeDue(DateTime dueDate, {DateTime? now}) {
  final today = dateOnly(now ?? DateTime.now());
  final due = dateOnly(dueDate);
  final diff = due.difference(today).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  if (diff == -1) return 'Yesterday';
  if (diff < -1) return '${-diff}d overdue';
  return formatShortDate(due);
}
