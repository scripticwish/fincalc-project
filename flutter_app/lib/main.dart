import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/finance_calculator.dart';
import 'models/finance_models.dart';

void main() {
  runApp(const FinCalcApp());
}

class FinCalcApp extends StatelessWidget {
  const FinCalcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FinCalc — Финансовый калькулятор',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E40AF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FinCalc · Экономика и финансы'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: const [
          LoanTab(),
          DepositTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.account_balance_outlined),
            selectedIcon: Icon(Icons.account_balance),
            label: 'Кредит',
          ),
          NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            selectedIcon: Icon(Icons.savings),
            label: 'Вклад',
          ),
        ],
      ),
    );
  }
}

class LoanTab extends StatefulWidget {
  const LoanTab({super.key});

  @override
  State<LoanTab> createState() => _LoanTabState();
}

class _LoanTabState extends State<LoanTab> {
  final _amountCtrl = TextEditingController(text: '500000');
  final _rateCtrl = TextEditingController(text: '14.5');
  final _monthsCtrl = TextEditingController(text: '24');

  LoanType _loanType = LoanType.annuity;
  LoanResult? _result;
  String? _error;

  void _calculate() {
    setState(() {
      _error = null;
      try {
        final principal = double.parse(_amountCtrl.text.replaceAll(',', '.'));
        final rate = double.parse(_rateCtrl.text.replaceAll(',', '.'));
        final months = int.parse(_monthsCtrl.text.trim());

        _result = FinanceCalculator.calculateLoan(
          LoanInput(
            principal: principal,
            annualRate: rate,
            termMonths: months,
            type: _loanType,
          ),
        );
      } on FormatException {
        _result = null;
        _error = 'Проверьте корректность введённых чисел.';
      } on ArgumentError catch (e) {
        _result = null;
        _error = e.message.toString();
      }
    });
  }

  void _copyCsv() {
    if (_result == null) return;
    final csv = FinanceCalculator.generateScheduleCsv(_result!);
    Clipboard.setData(ClipboardData(text: csv));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('CSV-график скопирован в буфер обмена')),
    );
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _rateCtrl.dispose();
    _monthsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _amountCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Сумма кредита (руб.)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _rateCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Ставка (% годовых)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _monthsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Срок (мес.)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SegmentedButton<LoanType>(
          segments: const [
            ButtonSegment(value: LoanType.annuity, label: Text('Аннуитетный')),
            ButtonSegment(
              value: LoanType.differentiated,
              label: Text('Дифференцированный'),
            ),
          ],
          selected: {_loanType},
          onSelectionChanged: (set) => setState(() => _loanType = set.first),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _calculate,
          icon: const Icon(Icons.calculate),
          label: const Text('Рассчитать кредит'),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                _error!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ),
        ],
        if (_result != null) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Результаты расчёта',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Divider(),
                  _MetricRow(
                    'Платёж (1-й мес.):',
                    '${_result!.firstMonthPayment.toStringAsFixed(2)} ₽',
                  ),
                  if (_loanType == LoanType.differentiated)
                    _MetricRow(
                      'Платёж (последний мес.):',
                      '${_result!.lastMonthPayment.toStringAsFixed(2)} ₽',
                    ),
                  _MetricRow(
                    'Общая сумма выплат:',
                    '${_result!.totalPayment.toStringAsFixed(2)} ₽',
                  ),
                  _MetricRow(
                    'Переплата по процентам:',
                    '${_result!.totalOverpayment.toStringAsFixed(2)} ₽',
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _copyCsv,
                    icon: const Icon(Icons.copy),
                    label: const Text('Скопировать график в CSV'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'График платежей (${_result!.schedule.length} мес.)',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Мес.')),
                DataColumn(label: Text('Платёж')),
                DataColumn(label: Text('Осн. долг')),
                DataColumn(label: Text('Проценты')),
                DataColumn(label: Text('Остаток')),
              ],
              rows: _result!.schedule
                  .map(
                    (row) => DataRow(
                      cells: [
                        DataCell(Text('${row.month}')),
                        DataCell(Text(row.payment.toStringAsFixed(2))),
                        DataCell(Text(row.principalPart.toStringAsFixed(2))),
                        DataCell(Text(row.interestPart.toStringAsFixed(2))),
                        DataCell(Text(row.remainingBalance.toStringAsFixed(2))),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ],
    );
  }
}

class DepositTab extends StatefulWidget {
  const DepositTab({super.key});

  @override
  State<DepositTab> createState() => _DepositTabState();
}

class _DepositTabState extends State<DepositTab> {
  final _amountCtrl = TextEditingController(text: '300000');
  final _rateCtrl = TextEditingController(text: '16.0');
  final _monthsCtrl = TextEditingController(text: '12');

  DepositType _depositType = DepositType.compoundMonthly;
  DepositResult? _result;
  String? _error;

  void _calculate() {
    setState(() {
      _error = null;
      try {
        final amount = double.parse(_amountCtrl.text.replaceAll(',', '.'));
        final rate = double.parse(_rateCtrl.text.replaceAll(',', '.'));
        final months = int.parse(_monthsCtrl.text.trim());

        _result = FinanceCalculator.calculateDeposit(
          DepositInput(
            initialAmount: amount,
            annualRate: rate,
            termMonths: months,
            type: _depositType,
          ),
        );
      } on FormatException {
        _result = null;
        _error = 'Проверьте корректность введённых чисел.';
      } on ArgumentError catch (e) {
        _result = null;
        _error = e.message.toString();
      }
    });
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _rateCtrl.dispose();
    _monthsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _amountCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Сумма вклада (руб.)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _rateCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Ставка (% годовых)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _monthsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Срок (мес.)',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SegmentedButton<DepositType>(
          segments: const [
            ButtonSegment(value: DepositType.simple, label: Text('Простой %')),
            ButtonSegment(
              value: DepositType.compoundMonthly,
              label: Text('Капитализация'),
            ),
          ],
          selected: {_depositType},
          onSelectionChanged: (set) => setState(() => _depositType = set.first),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _calculate,
          icon: const Icon(Icons.trending_up),
          label: const Text('Рассчитать вклад'),
        ),
        if (_error != null) ...[
          const SizedBox(height: 12),
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                _error!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ),
        ],
        if (_result != null) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Прогноз доходности',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Divider(),
                  _MetricRow(
                    'Итоговая сумма:',
                    '${_result!.finalAmount.toStringAsFixed(2)} ₽',
                  ),
                  _MetricRow(
                    'Чистый доход:',
                    '${_result!.totalProfit.toStringAsFixed(2)} ₽',
                  ),
                  _MetricRow(
                    'Эффективная ставка:',
                    '${_result!.effectiveRate.toStringAsFixed(2)} %',
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _MetricRow extends StatelessWidget {
  final String label;
  final String value;

  const _MetricRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
