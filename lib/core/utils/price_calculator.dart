import 'package:intl/intl.dart';

abstract final class PriceCalculator {
  static final bdtFormat = NumberFormat.currency(
    locale: 'bn_BD',
    symbol: '৳',
    decimalDigits: 0,
  );

  static String formatBdt(double amount) => bdtFormat.format(amount);
  static double calculateDiscount(double originalPrice, double discountedPrice) {
    if (originalPrice <= 0) return 0;
    final discount = ((originalPrice - discountedPrice) / originalPrice) * 100;
    return discount.clamp(0, 100);
  }

  static double calculateTax(double amount, double taxRate) {
    return amount * (taxRate / 100);
  }

  static double calculateTotalWithTax(double amount, double taxRate) {
    return amount + calculateTax(amount, taxRate);
  }

  static double applyCouponDiscount(double amount, double discountPercent) {
    final capped = discountPercent.clamp(0, 100);
    return amount * (1 - capped / 100);
  }

  static double calculateShippingCost({
    required double weight,
    required double distance,
    double baseRate = 5.0,
    double perKgRate = 2.0,
    double perKmRate = 0.5,
  }) {
    return baseRate + (weight * perKgRate) + (distance * perKmRate);
  }

  static double roundToTwo(double value) {
    return (value * 100).roundToDouble() / 100;
  }

  static bool isValidDiscount(double originalPrice, double discountedPrice) {
    return discountedPrice < originalPrice && discountedPrice > 0;
  }
}
