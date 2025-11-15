class PriceFormatter {
  static String format(double price) {
    return '\$${price.toStringAsFixed(2)}';
  }

  static String formatTotal(double total) {
    return 'Total: \$${total.toStringAsFixed(2)}';
  }
}
