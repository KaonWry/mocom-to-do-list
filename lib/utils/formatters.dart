String formatDateTime(DateTime? dt) {
  if (dt == null) return '-';
  final hour = dt.hour.toString().padLeft(2, '0');
  final minute = dt.minute.toString().padLeft(2, '0');
  final day = dt.day.toString().padLeft(2, '0');
  final month = dt.month.toString().padLeft(2, '0');
  return '$day/$month/${dt.year} • $hour:$minute';
}

String formatRemainingTime(DateTime deadline) {
  final diff = deadline.difference(DateTime.now());
  if (diff.isNegative) return 'Waktu habis!';

  if (diff.inDays > 0) {
    return '${diff.inDays}h ${diff.inHours % 24}j lagi';
  } else if (diff.inHours > 0) {
    return '${diff.inHours}j ${diff.inMinutes % 60}m lagi';
  } else if (diff.inMinutes > 0) {
    return '${diff.inMinutes}m ${diff.inSeconds % 60}d lagi';
  } else {
    return '${diff.inSeconds}d lagi!';
  }
}

/// "1:00 PM" style clock used on quest cards.
String formatClock(DateTime dt) {
  final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final minute = dt.minute.toString().padLeft(2, '0');
  final suffix = dt.hour >= 12 ? 'PM' : 'AM';
  return '$hour12:$minute $suffix';
}

/// "02:45:00" countdown for the stage timer.
String formatCountdown(DateTime? deadline) {
  if (deadline == null) return '--:--:--';
  final diff = deadline.difference(DateTime.now());
  if (diff.isNegative) return '00:00:00';
  final hours = diff.inHours.toString().padLeft(2, '0');
  final minutes = (diff.inMinutes % 60).toString().padLeft(2, '0');
  final seconds = (diff.inSeconds % 60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}

/// 14850 -> "14,850"
String formatNumber(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return '${value < 0 ? '-' : ''}$buffer';
}
