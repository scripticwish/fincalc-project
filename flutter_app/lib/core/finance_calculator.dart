import 'dart:math';
import '../models/finance_models.dart';

/// Бизнес-логика финансового калькулятора (порт ядра с C++).
class FinanceCalculator {
  static const double maxAmount = 1e9;
  static const double maxRate = 100.0;
  static const int maxMonths = 600;

  static double roundMoney(double value) {
    return (value * 100.0).roundToDouble() / 100.0;
  }

  static void validateLoanInput(LoanInput input) {
    if (input.principal.isNaN || input.principal <= 0) {
      throw ArgumentError('Сумма кредита должна быть больше 0.');
    }
    if (input.principal > maxAmount) {
      throw ArgumentError('Сумма кредита превышает допустимый лимит (1 млрд).');
    }
    if (input.annualRate.isNaN || input.annualRate < 0 || input.annualRate > maxRate) {
      throw ArgumentError('Процентная ставка должна быть в диапазоне от 0% до 100%.');
    }
    if (input.termMonths <= 0 || input.termMonths > maxMonths) {
      throw ArgumentError('Срок кредита должен быть от 1 до 600 месяцев.');
    }
  }

  static void validateDepositInput(DepositInput input) {
    if (input.initialAmount.isNaN || input.initialAmount <= 0) {
      throw ArgumentError('Сумма вклада должна быть больше 0.');
    }
    if (input.initialAmount > maxAmount) {
      throw ArgumentError('Сумма вклада превышает допустимый лимит (1 млрд).');
    }
    if (input.annualRate.isNaN || input.annualRate < 0 || input.annualRate > maxRate) {
      throw ArgumentError('Процентная ставка должна быть в диапазоне от 0% до 100%.');
    }
    if (input.termMonths <= 0 || input.termMonths > maxMonths) {
      throw ArgumentError('Срок вклада должен быть от 1 до 600 месяцев.');
    }
  }

  static LoanResult calculateLoan(LoanInput input) {
    validateLoanInput(input);

    final List<PaymentRow> schedule = [];
    final double monthlyRate = (input.annualRate / 100.0) / 12.0;
    double balance = input.principal;
    double totalPayment = 0.0;

    if (input.type == LoanType.annuity) {
      double monthlyPayment;
      if (monthlyRate == 0.0) {
        monthlyPayment = input.principal / input.termMonths;
      } else {
        final double factor = pow(1.0 + monthlyRate, input.termMonths).toDouble();
        monthlyPayment = input.principal * (monthlyRate * factor) / (factor - 1.0);
      }

      for (int month = 1; month <= input.termMonths; month++) {
        final double interest = balance * monthlyRate;
        double principalPart = monthlyPayment - interest;

        if (month == input.termMonths) {
          principalPart = balance;
          monthlyPayment = principalPart + interest;
        }

        balance -= principalPart;
        if (balance < 0.01) {
          balance = 0.0;
        }

        final row = PaymentRow(
          month: month,
          payment: roundMoney(monthlyPayment),
          principalPart: roundMoney(principalPart),
          interestPart: roundMoney(interest),
          remainingBalance: roundMoney(balance),
        );
        schedule.add(row);
        totalPayment += row.payment;
      }
    } else {
      final double basePrincipalPart = input.principal / input.termMonths;

      for (int month = 1; month <= input.termMonths; month++) {
        final double interest = balance * monthlyRate;
        final double principalPart =
            (month == input.termMonths) ? balance : basePrincipalPart;
        final double payment = principalPart + interest;

        balance -= principalPart;
        if (balance < 0.01) {
          balance = 0.0;
        }

        final row = PaymentRow(
          month: month,
          payment: roundMoney(payment),
          principalPart: roundMoney(principalPart),
          interestPart: roundMoney(interest),
          remainingBalance: roundMoney(balance),
        );
        schedule.add(row);
        totalPayment += row.payment;
      }
    }

    final roundedTotal = roundMoney(totalPayment);
    return LoanResult(
      firstMonthPayment: schedule.first.payment,
      lastMonthPayment: schedule.last.payment,
      totalPayment: roundedTotal,
      totalOverpayment: roundMoney(roundedTotal - input.principal),
      schedule: schedule,
    );
  }

  static DepositResult calculateDeposit(DepositInput input) {
    validateDepositInput(input);

    final double rateFraction = input.annualRate / 100.0;
    final double years = input.termMonths / 12.0;
    double finalAmount;

    if (input.type == DepositType.simple) {
      finalAmount = input.initialAmount * (1.0 + rateFraction * years);
    } else {
      final double monthlyRate = rateFraction / 12.0;
      finalAmount =
          input.initialAmount * pow(1.0 + monthlyRate, input.termMonths).toDouble();
    }

    final roundedFinal = roundMoney(finalAmount);
    final profit = roundMoney(roundedFinal - input.initialAmount);
    final effective = years > 0
        ? roundMoney(((finalAmount - input.initialAmount) / input.initialAmount) / years * 100.0)
        : 0.0;

    return DepositResult(
      finalAmount: roundedFinal,
      totalProfit: profit,
      effectiveRate: effective,
    );
  }

  /// Генерация CSV-строки с графиком платежей (для отчёта и экспорта)
  static String generateScheduleCsv(LoanResult result) {
    final buffer = StringBuffer();
    buffer.writeln('Month;Payment;Principal;Interest;RemainingBalance');
    for (final row in result.schedule) {
      buffer.writeln(
        '${row.month};'
        '${row.payment.toStringAsFixed(2)};'
        '${row.principalPart.toStringAsFixed(2)};'
        '${row.interestPart.toStringAsFixed(2)};'
        '${row.remainingBalance.toStringAsFixed(2)}',
      );
    }
    return buffer.toString();
  }
}
