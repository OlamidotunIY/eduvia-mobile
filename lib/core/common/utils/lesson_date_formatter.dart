/// Pure date/time formatting helpers for lessons and classroom schedules.
abstract final class LessonDateFormatter {
  static const _weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String formatDaysOfWeek(List<int> daysOfWeek) {
    if (daysOfWeek.isEmpty) return 'Flexible schedule';
    return daysOfWeek
        .where((d) => d >= 0 && d < _weekdays.length)
        .map((d) => _weekdays[d])
        .join(' & ');
  }

  /// Formats an `HH:mm` string (e.g. `14:30`) into `2:30 PM`.
  static String formatClockTime(String hhMm) {
    final parts = hhMm.split(':');
    if (parts.length < 2) return hhMm;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return hhMm;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    final displayMin = minute.toString().padLeft(2, '0');
    return '$displayHour:$displayMin $period';
  }

  /// Formats a [DateTime] into e.g. `Thu, Nov 13 · 9:00 AM`.
  static String formatDateAndTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final weekday = _weekdays[local.weekday % 7];
    final month = _months[local.month - 1];
    final hour = local.hour;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    final displayMin = local.minute.toString().padLeft(2, '0');
    return '$weekday, $month ${local.day} · $displayHour:$displayMin $period';
  }

  static String formatShortDate(DateTime dateTime) {
    final local = dateTime.toLocal();
    final month = _months[local.month - 1];
    return '$month ${local.day}, ${local.year}';
  }

  static String formatTimeOnly(DateTime dateTime) {
    final local = dateTime.toLocal();
    final hour = local.hour;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    final displayMin = local.minute.toString().padLeft(2, '0');
    return '$displayHour:$displayMin $period';
  }
}
