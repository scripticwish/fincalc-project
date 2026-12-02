#ifndef FINANCE_CORE_HPP
#define FINANCE_CORE_HPP

#include <string>
#include <vector>

namespace fincalc {

enum class LoanType {
    Annuity,        // Аннуитетный (равные платежи)
    Differentiated  // Дифференцированный (убывающие платежи)
};

enum class DepositType {
    Simple,         // Простые проценты (выплата в конце срока)
    CompoundMonthly // Сложные проценты (ежемесячная капитализация)
};

struct LoanInput {
    double principal;       // Сумма кредита (руб.)
    double annualRate;      // Годовая процентная ставка (%)
    int termMonths;         // Срок в месяцах
    LoanType type;          // Тип платежей
};

struct PaymentRow {
    int month;              // Номер месяца
    double payment;         // Общий платёж за месяц
    double principalPart;   // Погашение основного долга
    double interestPart;    // Погашение процентов
    double remainingBalance;// Остаток долга
};

struct LoanResult {
    double firstMonthPayment;   // Платёж в 1-й месяц
    double lastMonthPayment;    // Платёж в последний месяц
    double totalPayment;        // Общая сумма выплат
    double totalOverpayment;    // Переплата по процентам
    std::vector<PaymentRow> schedule; // График платежей
};

struct DepositInput {
    double initialAmount;   // Начальная сумма вклада (руб.)
    double annualRate;      // Годовая ставка (%)
    int termMonths;         // Срок в месяцах
    DepositType type;       // Тип начисления процентов
};

struct DepositResult {
    double finalAmount;     // Итоговая сумма к выдаче
    double totalProfit;     // Чистый доход (начисленные проценты)
    double effectiveRate;   // Эффективная годовая ставка (%)
};

// Округление до 2 знаков после запятой (копейки)
double roundMoney(double value);

// Валидация входных данных (выбрасывает std::invalid_argument при ошибке)
void validateLoanInput(const LoanInput& input);
void validateDepositInput(const DepositInput& input);

// Основные финансовые расчёты
LoanResult calculateLoan(const LoanInput& input);
DepositResult calculateDeposit(const DepositInput& input);

// Файловый ввод-вывод (CSV)
void exportScheduleToCsv(const std::string& filePath, const LoanResult& result);
std::vector<LoanInput> loadLoanScenariosFromCsv(const std::string& filePath);

} // namespace fincalc

#endif // FINANCE_CORE_HPP
