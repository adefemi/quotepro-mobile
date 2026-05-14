part of '../flow_screens.dart';

String _naira(int amount) => NumberFormat.currency(
  locale: 'en_NG',
  symbol: '₦',
  decimalDigits: 0,
).format(amount);

String _compactNaira(int amount) {
  if (amount >= 1000000) {
    final millions = amount / 1000000;
    final value = millions.toStringAsFixed(
      millions.truncateToDouble() == millions ? 0 : 1,
    );
    return '₦${value}M';
  }

  if (amount >= 1000) {
    return '₦${(amount / 1000).round()}K';
  }

  return _naira(amount);
}
