class CardParser {
  static String? extractCardNumber(String text) {
    // Match 13-19 digit card numbers with optional separators
    final regExp = RegExp(r'(\d[ -]*?){13,19}');
    final matches = regExp.allMatches(text);

    for (final match in matches) {
      final cleaned = match.group(0)!.replaceAll(RegExp(r'[^\d]'), '');

      // Validate card number length
      if (cleaned.length >= 13 && cleaned.length <= 19) {
        // Format as spaced groups
        return cleaned.replaceAllMapped(
          RegExp(r'.{4}'),
              (match) => '${match.group(0)} ',
        ).trim();
      }
    }
    return null;
  }

  static String? extractExpiryDate(String text) {
    // Match MM/YY, MM/YYYY, MM-YY, etc.
    final regExp = RegExp(r'(\d{2})\s*[/-]\s*(\d{2,4})');
    final match = regExp.firstMatch(text);

    if (match != null) {
      String month = match.group(1)!;
      String year = match.group(2)!;

      // Validate month
      final monthNum = int.tryParse(month);
      if (monthNum == null || monthNum < 1 || monthNum > 12) return null;

      // Convert 2-digit year to 4-digit
      if (year.length == 2) {
        year = '20$year';
      }

      return '$month/$year';
    }
    return null;
  }

  static String? extractCVV(String text) {
    // Match 3-4 digit CVV codes
    final regExp = RegExp(r'\b\d{3,4}\b');
    final match = regExp.firstMatch(text);
    return match?.group(0);
  }
}