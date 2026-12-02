#include <gtest/gtest.h>
#include "finance_core.hpp"
#include <cstdio>
#include <fstream>

using namespace fincalc;

// 1. Стандартный аннуитетный кредит
TEST(LoanCalculationTest, AnnuityStandardCase) {
    LoanInput input{100000.0, 12.0, 12, LoanType::Annuity};
    LoanResult res = calculateLoan(input);

    EXPECT_NEAR(res.firstMonthPayment, 8884.88, 0.05);
    EXPECT_EQ(res.schedule.size(), 12u);
    EXPECT_DOUBLE_EQ(res.schedule.back().remainingBalance, 0.0);
    EXPECT_NEAR(res.totalOverpayment, 6618.55, 0.5);
}

// 2. Стандартный дифференцированный кредит
TEST(LoanCalculationTest, DifferentiatedStandardCase) {
    LoanInput input{120000.0, 12.0, 12, LoanType::Differentiated};
    LoanResult res = calculateLoan(input);

    // 1-й месяц: 10000 (тело) + 1200 (1% от 120000) = 11200
    EXPECT_DOUBLE_EQ(res.firstMonthPayment, 11200.0);
    // Последний месяц: 10000 (тело) + 100 (1% от 10000) = 10100
    EXPECT_DOUBLE_EQ(res.lastMonthPayment, 10100.0);
    EXPECT_DOUBLE_EQ(res.totalOverpayment, 7800.0);
}

// 3. Граничный случай: рассрочка 0%
TEST(LoanCalculationTest, ZeroInterestRate) {
    LoanInput input{60000.0, 0.0, 6, LoanType::Annuity};
    LoanResult res = calculateLoan(input);

    EXPECT_DOUBLE_EQ(res.firstMonthPayment, 10000.0);
    EXPECT_DOUBLE_EQ(res.totalPayment, 60000.0);
    EXPECT_DOUBLE_EQ(res.totalOverpayment, 0.0);
}

// 4. Граничный случай: срок 1 месяц
TEST(LoanCalculationTest, SingleMonthLoan) {
    LoanInput input{10000.0, 12.0, 1, LoanType::Annuity};
    LoanResult res = calculateLoan(input);

    EXPECT_EQ(res.schedule.size(), 1u);
    EXPECT_DOUBLE_EQ(res.firstMonthPayment, 10100.0);
    EXPECT_DOUBLE_EQ(res.totalOverpayment, 100.0);
}

// 5. Валидация: отрицательная сумма и неверная ставка
TEST(ValidationTest, InvalidLoanInputsThrowException) {
    EXPECT_THROW(calculateLoan({-5000.0, 10.0, 12, LoanType::Annuity}), std::invalid_argument);
    EXPECT_THROW(calculateLoan({0.0, 10.0, 12, LoanType::Annuity}), std::invalid_argument);
    EXPECT_THROW(calculateLoan({10000.0, -1.0, 12, LoanType::Annuity}), std::invalid_argument);
    EXPECT_THROW(calculateLoan({10000.0, 150.0, 12, LoanType::Annuity}), std::invalid_argument);
    EXPECT_THROW(calculateLoan({10000.0, 10.0, 0, LoanType::Annuity}), std::invalid_argument);
    EXPECT_THROW(calculateLoan({10000.0, 10.0, 601, LoanType::Annuity}), std::invalid_argument);
}

// 6. Вклад: простые проценты
TEST(DepositCalculationTest, SimpleInterest) {
    DepositInput input{100000.0, 10.0, 12, DepositType::Simple};
    DepositResult res = calculateDeposit(input);

    EXPECT_DOUBLE_EQ(res.finalAmount, 110000.0);
    EXPECT_DOUBLE_EQ(res.totalProfit, 10000.0);
    EXPECT_DOUBLE_EQ(res.effectiveRate, 10.0);
}

// 7. Вклад: сложные проценты (ежемесячная капитализация)
TEST(DepositCalculationTest, CompoundInterest) {
    DepositInput input{100000.0, 12.0, 12, DepositType::CompoundMonthly};
    DepositResult res = calculateDeposit(input);

    // 100000 * (1.01)^12 = 112682.50
    EXPECT_NEAR(res.finalAmount, 112682.50, 0.05);
    EXPECT_NEAR(res.totalProfit, 12682.50, 0.05);
    EXPECT_NEAR(res.effectiveRate, 12.68, 0.02);
}

// 8. Файловый ввод-вывод: экспорт и чтение CSV
TEST(FileIOTest, ExportAndLoadCsv) {
    LoanInput input{12000.0, 0.0, 3, LoanType::Annuity};
    LoanResult res = calculateLoan(input);

    const std::string outPath = "test_schedule_out.csv";
    EXPECT_NO_THROW(exportScheduleToCsv(outPath, res));

    std::ifstream check(outPath);
    ASSERT_TRUE(check.is_open());
    std::string header;
    std::getline(check, header);
    EXPECT_EQ(header, "Month;Payment;Principal;Interest;RemainingBalance");
    check.close();
    std::remove(outPath.c_str());
}

TEST(FileIOTest, MissingFileThrowsRuntimeError) {
    EXPECT_THROW(loadLoanScenariosFromCsv("non_existent_file_123.csv"), std::runtime_error);
}
