import 'package:flutter_test/flutter_test.dart';
import 'package:fincalc_app/core/finance_calculator.dart';
import 'package:fincalc_app/models/finance_models.dart';

void main() {
  group('Loan Calculation Tests', () {
    test('Annuity standard case', () {
      const input = LoanInput(
        principal: 100000.0,
        annualRate: 12.0,
        termMonths: 12,
        type: LoanType.annuity,
      );
      final res = FinanceCalculator.calculateLoan(input);

      expect(res.firstMonthPayment, closeTo(8884.88, 0.05));
      expect(res.schedule.length, 12);
      expect(res.schedule.last.remainingBalance, 0.0);
      expect(res.totalOverpayment, closeTo(6618.55, 0.5));
    });

    test('Differentiated standard case', () {
      const input = LoanInput(
        principal: 120000.0,
        annualRate: 12.0,
        termMonths: 12,
        type: LoanType.differentiated,
      );
      final res = FinanceCalculator.calculateLoan(input);

      expect(res.firstMonthPayment, 11200.0);
      expect(res.lastMonthPayment, 10100.0);
      expect(res.totalOverpayment, 7800.0);
    });

    test('Edge case: 0% interest rate (installment)', () {
      const input = LoanInput(
        principal: 60000.0,
        annualRate: 0.0,
        termMonths: 6,
        type: LoanType.annuity,
      );
      final res = FinanceCalculator.calculateLoan(input);

      expect(res.firstMonthPayment, 10000.0);
      expect(res.totalPayment, 60000.0);
      expect(res.totalOverpayment, 0.0);
    });

    test('Edge case: 1 month loan', () {
      const input = LoanInput(
        principal: 10000.0,
        annualRate: 12.0,
        termMonths: 1,
        type: LoanType.annuity,
      );
      final res = FinanceCalculator.calculateLoan(input);

      expect(res.schedule.length, 1);
      expect(res.firstMonthPayment, 10100.0);
      expect(res.totalOverpayment, 100.0);
    });

    test('Validation: throws ArgumentError on invalid values', () {
      expect(
        () => FinanceCalculator.calculateLoan(
          const LoanInput(principal: -5000, annualRate: 10, termMonths: 12, type: LoanType.annuity),
        ),
        throwsArgumentError,
      );
      expect(
        () => FinanceCalculator.calculateLoan(
          const LoanInput(principal: 10000, annualRate: 150, termMonths: 12, type: LoanType.annuity),
        ),
        throwsArgumentError,
      );
      expect(
        () => FinanceCalculator.calculateLoan(
          const LoanInput(principal: 10000, annualRate: 10, termMonths: 0, type: LoanType.annuity),
        ),
        throwsArgumentError,
      );
    });
  });

  group('Deposit Calculation Tests', () {
    test('Simple interest calculation', () {
      const input = DepositInput(
        initialAmount: 100000.0,
        annualRate: 10.0,
        termMonths: 12,
        type: DepositType.simple,
      );
      final res = FinanceCalculator.calculateDeposit(input);

      expect(res.finalAmount, 110000.0);
      expect(res.totalProfit, 10000.0);
      expect(res.effectiveRate, 10.0);
    });

    test('Compound monthly interest calculation', () {
      const input = DepositInput(
        initialAmount: 100000.0,
        annualRate: 12.0,
        termMonths: 12,
        type: DepositType.compoundMonthly,
      );
      final res = FinanceCalculator.calculateDeposit(input);

      expect(res.finalAmount, closeTo(112682.50, 0.05));
      expect(res.totalProfit, closeTo(12682.50, 0.05));
      expect(res.effectiveRate, closeTo(12.68, 0.02));
    });
  });

  group('CSV Export Tests', () {
    test('Generates valid CSV with header and rows', () {
      const input = LoanInput(
        principal: 12000.0,
        annualRate: 0.0,
        termMonths: 3,
        type: LoanType.annuity,
      );
      final res = FinanceCalculator.calculateLoan(input);
      final csv = FinanceCalculator.generateScheduleCsv(res);

      final lines = csv.trim().split('\n');
      expect(lines.length, 4); // 1 header + 3 months
      expect(lines.first, 'Month;Payment;Principal;Interest;RemainingBalance');
      expect(lines.last, '3;4000.00;4000.00;0.00;0.00');
    });
  });
}
