import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

// ---------- Money ----------

/// The API sends money as text ("15000.00") so no paisa are lost.
double parseMoney(dynamic value) => double.parse(value.toString());

/// 15000 -> "Rs 15,000", 100500 -> "Rs 1,00,500" (Nepali grouping, as in the
/// mockups). Paisa are only shown when there are any: "Rs 99.50".
String formatMoney(double amount) {
  final hasPaisa = (amount.abs() * 100).round() % 100 != 0;
  final pattern = hasPaisa ? '#,##,##0.00' : '#,##,##0';
  final text = NumberFormat(pattern, 'en_US').format(amount.abs());
  return amount < 0 ? '-Rs $text' : 'Rs $text';
}

/// "15,000" -> "15000", ready to send to the API.
String cleanAmount(String text) => text.replaceAll(',', '').trim();

/// "100500.5" -> "1,00,500.5": adds the commas while keeping what was typed.
String groupDigits(String amount) {
  final parts = cleanAmount(amount).split('.');
  final whole = int.tryParse(parts.first);
  if (whole == null) return amount; // empty or not a number
  parts[0] = NumberFormat('#,##,##0', 'en_US').format(whole);
  return parts.join('.');
}

/// Adds the commas while the user types an amount.
class MoneyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = groupDigits(newValue.text);
    // Keep the cursor in front of the same characters as before.
    final afterCursor = cleanAmount(newValue.selection.textAfter(newValue.text))
        .length;
    var cursor = text.length;
    for (var passed = 0; passed < afterCursor && cursor > 0; cursor--) {
      if (text[cursor - 1] != ',') passed++;
    }
    // Stop before a comma, so backspace deletes a digit and not the comma.
    if (cursor > 0 && text[cursor - 1] == ',') cursor--;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}

/// Same rule as the backend: more than 0, up to 8 digits and 2 decimals.
String? validateAmount(String? text) {
  final amount = cleanAmount(text ?? '');
  if (amount.isEmpty) return 'Enter an amount';
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(amount)) {
    return 'Enter a number like 1500 or 1500.50';
  }
  if (double.parse(amount) <= 0) return 'Amount must be more than 0';
  if (double.parse(amount) >= 100000000) return 'Amount is too large';
  return null;
}

// ---------- Dates ----------

/// The format the API expects: 2026-12-20.
String apiDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

/// The format people read: 20 Dec 2026.
String formatDate(DateTime date) => DateFormat('d MMM yyyy').format(date);

/// Without the year, for lists: 28 Dec.
String shortDate(DateTime date) => DateFormat('d MMM').format(date);

/// "Sunday, 20 December", above the greeting on the home screen.
String longDate(DateTime date) => DateFormat('EEEE, d MMMM').format(date);

/// "Today", "Yesterday" or the date.
String friendlyDate(DateTime date) {
  final now = DateTime.now();
  final text = apiDate(date);
  if (text == apiDate(now)) return 'Today';
  if (text == apiDate(DateTime(now.year, now.month, now.day - 1))) {
    return 'Yesterday';
  }
  return formatDate(date);
}

/// "2026-12" -> "Dec" (chart labels) or "December" (headings).
String shortMonth(String month) =>
    DateFormat('MMM').format(DateTime.parse('$month-01'));
String longMonth(String month) =>
    DateFormat('MMMM').format(DateTime.parse('$month-01'));

// ---------- Text ----------

/// Empty text becomes null, because optional API fields expect null.
String? emptyToNull(String text) => text.trim().isEmpty ? null : text.trim();

bool looksLikeEmail(String text) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text.trim());

/// Rules for a new password, the same as in the backend: at least
/// 8 characters, at most 72 bytes.
String? validatePassword(String? text) {
  final password = text ?? '';
  if (password.length < 8) return 'Use at least 8 characters';
  if (utf8.encode(password).length > 72) return 'Password is too long';
  return null;
}
