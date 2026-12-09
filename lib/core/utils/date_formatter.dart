import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static const List<String> _indonesianMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String formatDate(DateTime dateTime) {
    final local = dateTime.toLocal();
    final month = _indonesianMonths[local.month - 1];
    return '${local.day} $month ${local.year}';
  }

  static String formatDateTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    final time = DateFormat('HH:mm').format(local);
    return '${formatDate(local)}, $time';
  }

  static String formatRelative(DateTime dateTime) {
    final local = dateTime.toLocal();
    final now = DateTime.now();
    final diff = now.difference(local);

    if (diff.inSeconds < 60) {
      return 'Baru saja';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes} menit lalu';
    }
    if (diff.inHours < 24 && local.day == now.day) {
      return '${diff.inHours} jam lalu';
    }
    if (diff.inDays == 1 ||
        (diff.inHours < 48 &&
            local.day == now.subtract(const Duration(days: 1)).day)) {
      return 'Kemarin, ${DateFormat('HH:mm').format(local)}';
    }
    return formatDateTime(local);
  }

  static String formatDuration(int totalSeconds) {
    if (totalSeconds < 0) return '0 dtk';
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    if (minutes == 0) {
      return '$seconds dtk';
    }
    final paddedSeconds = seconds.toString().padLeft(2, '0');
    return '${minutes}m ${paddedSeconds}d';
  }

  static String formatTimerClock(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final minutes = (safe ~/ 60).toString().padLeft(2, '0');
    final seconds = (safe % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
