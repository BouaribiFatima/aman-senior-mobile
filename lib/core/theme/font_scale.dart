import 'package:flutter_riverpod/flutter_riverpod.dart';

class FontScaleNotifier extends Notifier<double> {
  @override
  double build() => 1.0;
  void set(double value) => state = value.clamp(1.0, 1.5);
}

final fontScaleProvider = NotifierProvider<FontScaleNotifier, double>(
  FontScaleNotifier.new,
);
