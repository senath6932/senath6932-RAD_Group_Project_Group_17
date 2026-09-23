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

    if (lower.contains('asb') ||
        lower.contains('glamour') ||
        lower.contains('thilakawardhana') ||
        lower.contains('nolimit') ||
        lower.contains('molly') ||
        lower.contains('fashion bug') ||
        lower.contains('odel') ||
        lower.contains('hameedia') ||
        lower.contains('house of fashion') ||
        lower.contains('cool planet') ||
        lower.contains('apparel') ||
        lower.contains('clothing') ||
        lower.contains('garments') ||
        lower.contains('boutique') ||
        lower.contains('fashion') ||
        lower.contains('textiles') ||
        lower.contains('mens wear') ||
        lower.contains('ladies wear') ||
        lower.contains('kids wear') ||
        lower.contains('footwear') ||
        lower.contains('shoes')) {
      return 'Shopping';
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
