import 'dart:convert';

import 'package:flutter/foundation.dart';

void prettyPrintJson(dynamic data) {
  try {
    const encoder = JsonEncoder.withIndent('  ');
    debugPrint(encoder.convert(data));
  } catch (e) {
    debugPrint("JSON PRINT ERROR: $e");
    debugPrint(data.toString());
  }
}
