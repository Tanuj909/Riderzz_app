import 'package:flutter/services.dart';

/// Shared input formatters used across forms.
class AppInputFormatters {
  AppInputFormatters._();

  static final RegExp _emojiRegex = RegExp(
    r'[\u{1F1E6}-\u{1F1FF}]|'
    r'[\u{1F300}-\u{1FAFF}]|'
    r'[\u{2600}-\u{27BF}]|'
    r'[\u{2B50}-\u{2B55}]|'
    r'[\u{FE00}-\u{FE0F}]|'
    r'[\u{200D}]|'
    r'[\u{20E3}]|'
    r'[\u{E0020}-\u{E007F}]',
    unicode: true,
  );

  /// Blocks emoji, flag, pictograph, and variation selector characters.
  static final TextInputFormatter noEmoji =
      FilteringTextInputFormatter.deny(_emojiRegex);
}
