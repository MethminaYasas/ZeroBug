import '../models/detected_item.dart';
import 'ocr_service.dart';

class DetectionService {
  List<DetectedItem> detectSensitiveData(List<OcrLine> lines) {
    final List<DetectedItem> results = [];
    final Set<String> foundItems = {};

    void addItem(
      String category,
      String value,
      String explanation,
      OcrLine line,
    ) {
      final cleanedValue = value.trim();

      if (cleanedValue.isEmpty) return;

      final key = '$category:${cleanedValue.toLowerCase()}';

      if (foundItems.add(key)) {
        results.add(
          DetectedItem(
            category: category,
            value: cleanedValue,
            explanation: explanation,
            boundingBox: line.boundingBox,
          ),
        );
      }
    }

    for (final line in lines) {
      final text = line.text;
      final lowerLine = text.toLowerCase();

      // Email addresses
      final emailRegex = RegExp(
        r'\b[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}\b',
        caseSensitive: false,
      );

      for (final match in emailRegex.allMatches(text)) {
        addItem(
          'Email Address',
          match.group(0)!,
          'An email address may reveal personal information.',
          line,
        );
      }

      // Sri Lankan old NIC numbers
      final oldNicRegex = RegExp(
        r'\b\d{9}[VX]\b',
        caseSensitive: false,
      );

      for (final match in oldNicRegex.allMatches(text)) {
        addItem(
          'NIC Number',
          match.group(0)!,
          'This may be a Sri Lankan National Identity Card number.',
          line,
        );
      }

      // Possible new NIC numbers
      final newNicRegex = RegExp(r'\b\d{12}\b');

      for (final match in newNicRegex.allMatches(text)) {
        addItem(
          'Possible NIC Number',
          match.group(0)!,
          'This 12-digit number may be an identity number. Please verify it.',
          line,
        );
      }

      // Sri Lankan mobile numbers
      final phoneRegex = RegExp(
        r'(?<!\d)(?:\+94|0094|0)?7\d{8}(?!\d)',
      );

      for (final match in phoneRegex.allMatches(text)) {
        addItem(
          'Phone Number',
          match.group(0)!,
          'This may be a personal mobile phone number.',
          line,
        );
      }

      // OTP / verification codes
      if (RegExp(
        r'\b(otp|one[- ]time password|verification code|security code)\b',
      ).hasMatch(lowerLine)) {
        final otpRegex = RegExp(r'\b\d{4,8}\b');

        for (final match in otpRegex.allMatches(text)) {
          addItem(
            'OTP / Verification Code',
            match.group(0)!,
            'A verification code should not be shared with others.',
            line,
          );
        }
      }

      // Bank account numbers
      if (RegExp(
        r'\b(bank account|account number|account no|a/c no)\b',
      ).hasMatch(lowerLine)) {
        final numberRegex = RegExp(r'\b\d{6,20}\b');

        for (final match in numberRegex.allMatches(text)) {
          addItem(
            'Bank Account Number',
            match.group(0)!,
            'This may be a private bank account number.',
            line,
          );
        }
      }

      // Payment card numbers
      if (RegExp(
        r'\b(credit card|debit card|card number|visa|mastercard)\b',
      ).hasMatch(lowerLine)) {
        final cardRegex = RegExp(r'\b\d{13,19}\b');

        for (final match in cardRegex.allMatches(text)) {
          addItem(
            'Payment Card Number',
            match.group(0)!,
            'This may be sensitive payment card information.',
            line,
          );
        }
      }

      // Passwords and PINs
      if (RegExp(
        r'\b(password|passcode|pin code|secret pin)\b',
      ).hasMatch(lowerLine)) {
        addItem(
          'Password / PIN',
          text,
          'This line may contain a password or private PIN.',
          line,
        );
      }

      // Addresses
      if (RegExp(
        r'\b(address|residential address|home address)\b',
      ).hasMatch(lowerLine)) {
        addItem(
          'Possible Address',
          text,
          'This line may reveal a residential or personal address.',
          line,
        );
      }
    }

    return results;
  }
}
