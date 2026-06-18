import 'package:flutter/material.dart';
import '../services/currency_service.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final TextEditingController _amountController = TextEditingController(text: '1');
  String _fromCurrency = 'USD';
  String _toCurrency = 'UAH';
  double? _result;
  bool _isLoading = false;
  String? _error;
  Map<String, double>? _allRates;

  final List<String> _currencies = [
    'USD', 'EUR', 'UAH', 'GBP', 'PLN', 'CZK', 'JPY', 'CHF', 'CAD', 'AUD', 'TRY'
  ];

  @override
  void initState() {
    super.initState();
    _convert();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _convert() async {
    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      setState(() { _error = 'Введіть коректну суму'; _result = null; });
      return;
    }

    setState(() { _isLoading = true; _error = null; });

    try {
      final result = await CurrencyService.convert(_fromCurrency, _toCurrency, amount);
      final rates = await CurrencyService.fetchRates(_fromCurrency);
      setState(() {
        _result = result;
        _allRates = rates;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Помилка з\'єднання з сервером';
        _isLoading = false;
      });
    }
  }

  void _swapCurrencies() {
    setState(() {
      final temp = _fromCurrency;
      _fromCurrency = _toCurrency;
      _toCurrency = temp;
      _result = null;
    });
    _convert();
  }

  String _getCurrencyFlag(String code) {
    switch (code) {
      case 'USD': return '🇺🇸';
      case 'EUR': return '🇪🇺';
      case 'UAH': return '🇺🇦';
      case 'GBP': return '🇬🇧';
      case 'PLN': return '🇵🇱';
      case 'CZK': return '🇨🇿';
      case 'JPY': return '🇯🇵';
      case 'CHF': return '🇨🇭';
      case 'CAD': return '🇨🇦';
      case 'AUD': return '🇦🇺';
      case 'TRY': return '🇹🇷';
      default: return '💱';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Конвертер валют'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _convert,
            tooltip: 'Оновити курси',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    TextField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        labelText: 'Сума',
                        prefixIcon: const Icon(Icons.attach_money, size: 28),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                      ),
                      onSubmitted: (_) => _convert(),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(child: _buildCurrencyDropdown(
                          value: _fromCurrency,
                          label: 'З',
                          onChanged: (val) {
                            setState(() { _fromCurrency = val!; });
                            _convert();
                          },
                        )),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: IconButton(
                            onPressed: _swapCurrencies,
                            icon: const Icon(Icons.swap_horiz, size: 32, color: Colors.blue),
                            tooltip: 'Поміняти',
                          ),
                        ),
                        Expanded(child: _buildCurrencyDropdown(
                          value: _toCurrency,
                          label: 'В',
                          onChanged: (val) {
                            setState(() { _toCurrency = val!; });
                            _convert();
                          },
                        )),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _convert,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                                width: 24, height: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                            : const Text('Конвертувати',
                                style: TextStyle(fontSize: 18)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Card(
                color: Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.error, color: Colors.red),
                      const SizedBox(width: 12),
                      Expanded(child: Text(_error!,
                          style: const TextStyle(color: Colors.red))),
                    ],
                  ),
                ),
              ),
            if (_result != null) ...[
              Card(
                elevation: 4,
                color: Colors.green[50],
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        '${_amountController.text} $_fromCurrency =',
                        style: const TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_result!.toStringAsFixed(2)} $_toCurrency',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_getCurrencyFlag(_fromCurrency)} → ${_getCurrencyFlag(_toCurrency)}',
                        style: const TextStyle(fontSize: 24),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_allRates != null) _buildRatesTable(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCurrencyDropdown({
    required String value,
    required String label,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[400]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: _currencies.map((currency) {
            return DropdownMenuItem(
              value: currency,
              child: Row(
                children: [
                  Text(_getCurrencyFlag(currency), style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 8),
                  Text(currency, style: const TextStyle(fontSize: 16)),
                ],
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildRatesTable() {
    final filteredRates = _allRates!.entries
        .where((e) => _currencies.contains(e.key) && e.key != _fromCurrency)
        .toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Курси 1 $_fromCurrency:',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            ...filteredRates.map((entry) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Text(_getCurrencyFlag(entry.key), style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  Text(
                    CurrencyService.currencyNames[entry.key] ?? '',
                    style: TextStyle(color: Colors.grey[600], fontSize: 13),
                  ),
                  const Spacer(),
                  Text(
                    entry.value.toStringAsFixed(entry.value > 100 ? 2 : 4),
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}
