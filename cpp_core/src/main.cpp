#include "finance_core.hpp"
#include <iomanip>
#include <iostream>

int main() {
    using namespace fincalc;

    std::cout << "=== FinCalc C++ Core Demo ===\n\n";

    try {
        // 1. Пример расчёта аннуитетного кредита
        LoanInput loan{500000.0, 14.5, 24, LoanType::Annuity};
        LoanResult loanRes = calculateLoan(loan);

        std::cout << std::fixed << std::setprecision(2);
        std::cout << "[Кредит: 500 000 руб., 14.5%, 24 мес., Аннуитетный]\n";
        std::cout << "  Ежемесячный платёж: " << loanRes.firstMonthPayment << " руб.\n";
        std::cout << "  Общая сумма выплат: " << loanRes.totalPayment << " руб.\n";
        std::cout << "  Переплата:          " << loanRes.totalOverpayment << " руб.\n\n";

        // Экспорт графика в CSV
        exportScheduleToCsv("payment_schedule.csv", loanRes);
        std::cout << "-> График платежей сохранён в файл payment_schedule.csv\n\n";

        // 2. Пример расчёта вклада со сложным процентом
        DepositInput dep{300000.0, 16.0, 12, DepositType::CompoundMonthly};
        DepositResult depRes = calculateDeposit(dep);

        std::cout << "[Вклад: 300 000 руб., 16%, 12 мес., Капитализация]\n";
        std::cout << "  Итоговая сумма:     " << depRes.finalAmount << " руб.\n";
        std::cout << "  Чистый доход:       " << depRes.totalProfit << " руб.\n";
        std::cout << "  Эффективная ставка: " << depRes.effectiveRate << " %\n\n";

        // 3. Чтение пакетных сценариев из CSV (если файл существует)
        try {
            auto scenarios = loadLoanScenariosFromCsv("data/sample_scenarios.csv");
            std::cout << "[Загружено сценариев из CSV: " << scenarios.size() << "]\n";
            for (size_t i = 0; i < scenarios.size(); ++i) {
                auto r = calculateLoan(scenarios[i]);
                std::cout << "  Сценарий #" << (i + 1)
                          << ": платёж 1 мес = " << r.firstMonthPayment
                          << " руб., переплата = " << r.totalOverpayment << " руб.\n";
            }
        } catch (const std::exception& e) {
            std::cout << "(Примечание: " << e.what() << ")\n";
        }

    } catch (const std::exception& ex) {
        std::cerr << "Ошибка: " << ex.what() << "\n";
        return 1;
    }

    return 0;
}
