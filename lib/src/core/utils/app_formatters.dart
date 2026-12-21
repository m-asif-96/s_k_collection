import 'package:intl/intl.dart';
import 'package:s_k_collection/src/core/constants/app_constants.dart';

/// Pure formatting helpers for PKR prices, discounts, and order dates.
class AppFormatters {
  AppFormatters._();

  static final NumberFormat _currency = NumberFormat('#,##0', 'en_US');
  static final DateFormat _date = DateFormat('dd MMM yyyy, hh:mm a');

  static String formatPkr(num amount) {
    return '${AppConstants.currencyPrefix} ${_currency.format(amount.round())}';
  }

  static String formatDate(DateTime date) => _date.format(date);

  static int discountPercent({
    required num price,
    required num? salePrice,
  }) {
    if (salePrice == null || salePrice <= 0 || salePrice >= price || price <= 0) {
      return 0;
    }
    return (((price - salePrice) / price) * 100).round();
  }
}
