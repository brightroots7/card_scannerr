import 'package:flutter/material.dart';
import 'scanner_screen.dart';
import 'models/card_details.dart';

export 'scanner_screen.dart';
export 'models/card_details.dart';

Future<CardDetails?> startCardScanner(BuildContext context) async {
  return await Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const ScannerScreen()),
  );
}