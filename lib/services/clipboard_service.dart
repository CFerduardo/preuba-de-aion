import 'package:flutter/services.dart';

class ClipboardService {
  ClipboardService._();

  static Future<void> copyText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
  }

  static Future<String?> pasteText() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    final String? rawText = data?.text;
    if (rawText == null) {
      return null;
    }
    final String trimmed = rawText.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}