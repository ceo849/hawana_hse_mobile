import 'dart:html' as html;
import 'package:flutter_riverpod/flutter_riverpod.dart';

final isOfflineProvider = StreamProvider<bool>((ref) {
  return Stream<bool>.periodic(
    const Duration(seconds: 1),
    (_) => !(html.window.navigator.onLine ?? true),
  );
});