import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

class CurrencyUtil {
  static String localizePrice(BuildContext context, String usdPriceStr) {
    // Extract numerical value from string like "$12.99"
    final cleanStr = usdPriceStr.replaceAll(RegExp(r'[^0-9.]'), '');
    final double usdAmount = double.tryParse(cleanStr) ?? 0.0;
    
    if (usdAmount == 0.0) return usdPriceStr; // Fallback

    // Get current country code
    final locale = View.of(context).platformDispatcher.locale;
    final countryCode = locale.countryCode ?? 'US';

    double convertedAmount = usdAmount;
    String currencyCode = 'USD';
    int decimalDigits = 2;

    switch (countryCode) {
      case 'IN': // India
        convertedAmount = usdAmount * 83.5;
        currencyCode = 'INR';
        decimalDigits = 0; // Usually no decimals for INR in clean UI
        break;
      case 'GB': // UK
        convertedAmount = usdAmount * 0.79;
        currencyCode = 'GBP';
        break;
      case 'EU': // Eurozone (general fallback)
      case 'DE':
      case 'FR':
      case 'IT':
      case 'ES':
        convertedAmount = usdAmount * 0.92;
        currencyCode = 'EUR';
        break;
      case 'AU': // Australia
        convertedAmount = usdAmount * 1.5;
        currencyCode = 'AUD';
        break;
      case 'CA': // Canada
        convertedAmount = usdAmount * 1.35;
        currencyCode = 'CAD';
        break;
      case 'JP': // Japan
        convertedAmount = usdAmount * 150.0;
        currencyCode = 'JPY';
        decimalDigits = 0;
        break;
      default:
        // Default to USD
        currencyCode = 'USD';
        break;
    }

    final format = NumberFormat.simpleCurrency(
      name: currencyCode,
      decimalDigits: decimalDigits,
    );
    
    return format.format(convertedAmount);
  }
}
