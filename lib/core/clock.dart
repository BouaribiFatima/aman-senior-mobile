import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef Now = DateTime Function();

final clockProvider = Provider<Now>((ref) => DateTime.now);

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
