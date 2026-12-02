enum LoanType {
  annuity,        // Аннуитетный
  differentiated, // Дифференцированный
}

enum DepositType {
  simple,          // Простые проценты
  compoundMonthly, // Ежемесячная капитализация
}

class LoanInput {
  final double principal;
  final double annualRate;
  final int termMonths;
  final LoanType type;

  const LoanInput({
    required this.principal,
    required this.annualRate,
    required this.termMonths,
    required this.type,
  });
}

class PaymentRow {
  final int month;
  final double payment;
  final double principalPart;
  final double interestPart;
  final double remainingBalance;

  const PaymentRow({
    required this.month,
    required this.payment,
    required this.principalPart,
    required this.interestPart,
    required this.remainingBalance,
  });
}

class LoanResult {
  final double firstMonthPayment;
  final double lastMonthPayment;
  final double totalPayment;
  final double totalOverpayment;
  final List<PaymentRow> schedule;

  const LoanResult({
    required this.firstMonthPayment,
    required this.lastMonthPayment,
    required this.totalPayment,
    required this.totalOverpayment,
    required this.schedule,
  });
}

class DepositInput {
  final double initialAmount;
  final double annualRate;
  final int termMonths;
  final DepositType type;

  const DepositInput({
    required this.initialAmount,
    required this.annualRate,
    required this.termMonths,
    required this.type,
  });
}

class DepositResult {
  final double finalAmount;
  final double totalProfit;
  final double effectiveRate;

  const DepositResult({
    required this.finalAmount,
    required this.totalProfit,
    required this.effectiveRate,
  });
}
