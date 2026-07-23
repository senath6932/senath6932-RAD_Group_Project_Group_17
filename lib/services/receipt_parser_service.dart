class ParsedReceipt {
  final String merchant;
  final double amount;
  final String category;

  ParsedReceipt({
    required this.merchant,
    required this.amount,
    required this.category,
  });
}

class ReceiptParserService {
  ParsedReceipt parse(String text) {
    final lines = text
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .toList();

    final merchant = lines.isNotEmpty ? lines.first.trim() : 'Unknown';

    final amount = _extractHighestAmount(text);
    final category = _detectCategory(text);

    return ParsedReceipt(
      merchant: merchant,
      amount: amount,
      category: category,
    );
  }

  double _extractHighestAmount(String text) {
    final regex = RegExp(r'(\d+[.,]\d{2})');
    final matches = regex.allMatches(text);

    double highest = 0;

    for (final match in matches) {
      final value = double.tryParse(match.group(0)!.replaceAll(',', '.')) ?? 0;

      if (value > highest) {
        highest = value;
      }
    }

    return highest;
  }

  String _detectCategory(String text) {
    final lower = text.toLowerCase();

    if (lower.contains('kfc') ||
        lower.contains('pizza') ||
        lower.contains('restaurant') ||
        lower.contains('cafe')) {
      return 'Food';
    }

    if (lower.contains('uber') ||
        lower.contains('taxi') ||
        lower.contains('bus')) {
      return 'Transport';
    }

    if (lower.contains('electricity') || lower.contains('water')) {
      return 'Bills';
    }

    return 'Other';
  }
}
