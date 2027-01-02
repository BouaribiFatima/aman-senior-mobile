/// Heure locale « HH:mm » d'un instant (stocké en UTC).
String formatTime(DateTime instant) {
  final l = instant.toLocal();
  return '${l.hour.toString().padLeft(2, '0')}:'
      '${l.minute.toString().padLeft(2, '0')}';
}

String _two(int n) => n.toString().padLeft(2, '0');

/// Date locale « JJ/MM/AAAA ».
String formatDate(DateTime instant) {
  final l = instant.toLocal();
  return '${_two(l.day)}/${_two(l.month)}/${l.year}';
}

/// « JJ/MM/AAAA à HH:mm ».
String formatDateTime(DateTime instant) =>
    '${formatDate(instant)} à ${formatTime(instant)}';
