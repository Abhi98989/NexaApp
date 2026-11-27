class Helpers {
  static String currency(num amount) => 'Rs ${amount.round()}';
  static String percent(double value) => '${(value * 100).round()}%';
}
