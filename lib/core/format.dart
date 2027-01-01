/// Heure locale « HH:mm » d'un instant (stocké en UTC).
String formatTime(DateTime instant) {
  final l = instant.toLocal();
  return '${l.hour.toString().padLeft(2, '0')}:'
      '${l.minute.toString().padLeft(2, '0')}';
}
