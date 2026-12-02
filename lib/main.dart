import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() {
  // ProviderScope holds all Riverpod state. No keys, no server, no sign-in:
  // everything is stored on the device.
  runApp(const ProviderScope(child: App()));
}
