import 'dart:convert';
import 'package:http/http.dart' as http;

class CurrencyRate {
  final String code;
  final String name;
  final double rate;

  CurrencyRate({required this.code, required this.name, required this.rate});
}

class CurrencyService {
  static const String _baseUrl = 'https://open.er-api.com/v6/latest';

  static const Map<String, String> currencyNames = {
    'USD': 'Долар США',
    'EUR': 'Євро',
    'UAH': 'Гривня',
    'GBP': 'Фунт стерлінгів',
    'PLN': 'Злотий',
    'CZK': 'Чеська крона',
    'JPY': 'Японська єна',
    'CHF': 'Швейцарський франк',
    'CAD': 'Канадський долар',
    'AUD': 'Австралійський долар',
    'TRY': 'Турецька ліра',
  };

  static Future<Map<String, double>> fetchRates(String baseCurrency) async {
    final url = Uri.parse('$_baseUrl/$baseCurrency');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final rates = data['rates'] as Map<String, dynamic>;
      return rates.map((key, value) => MapEntry(key, (value as num).toDouble()));
    } else {
      throw Exception('Помилка завантаження курсів: ${response.statusCode}');
    }
  }

  static Future<double> convert(String from, String to, double amount) async {
    final rates = await fetchRates(from);
    final rate = rates[to];
    if (rate == null) throw Exception('Валюта $to не знайдена');
    return amount * rate;
  }
}
