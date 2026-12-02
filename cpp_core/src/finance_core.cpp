#include "finance_core.hpp"

#include <cmath>
#include <fstream>
#include <iomanip>
#include <sstream>
#include <stdexcept>

namespace fincalc {

constexpr double MAX_AMOUNT = 1e9;     // 1 миллиард
constexpr double MAX_RATE = 100.0;     // 100% годовых
constexpr int MAX_MONTHS = 600;        // 50 лет

double roundMoney(double value) {
    return std::round(value * 100.0) / 100.0;
}

void validateLoanInput(const LoanInput& input) {
    if (std::isnan(input.principal) || input.principal <= 0.0) {
        throw std::invalid_argument("Сумма кредита должна быть больше 0.");
    }
    if (input.principal > MAX_AMOUNT) {
        throw std::invalid_argument("Сумма кредита превышает допустимый лимит (1 млрд).");
    }
    if (std::isnan(input.annualRate) || input.annualRate < 0.0 || input.annualRate > MAX_RATE) {
        throw std::invalid_argument("Процентная ставка должна быть в диапазоне от 0% до 100%.");
    }
    if (input.termMonths <= 0 || input.termMonths > MAX_MONTHS) {
        throw std::invalid_argument("Срок кредита должен быть от 1 до 600 месяцев.");
    }
}

void validateDepositInput(const DepositInput& input) {
    if (std::isnan(input.initialAmount) || input.initialAmount <= 0.0) {
        throw std::invalid_argument("Сумма вклада должна быть больше 0.");
    }
    if (input.initialAmount > MAX_AMOUNT) {
        throw std::invalid_argument("Сумма вклада превышает допустимый лимит (1 млрд).");
    }
    if (std::isnan(input.annualRate) || input.annualRate < 0.0 || input.annualRate > MAX_RATE) {
        throw std::invalid_argument("Процентная ставка должна быть в диапазоне от 0% до 100%.");
    }
    if (input.termMonths <= 0 || input.termMonths > MAX_MONTHS) {
        throw std::invalid_argument("Срок вклада должен быть от 1 до 600 месяцев.");
    }
}

LoanResult calculateLoan(const LoanInput& input) {
    validateLoanInput(input);

    LoanResult result{};
    result.schedule.reserve(input.termMonths);

    const double monthlyRate = (input.annualRate / 100.0) / 12.0;
    double balance = input.principal;
    double totalPayment = 0.0;

    if (input.type == LoanType::Annuity) {
        double monthlyPayment = 0.0;
        if (monthlyRate == 0.0) {
            monthlyPayment = input.principal / input.termMonths;
        } else {
            double factor = std::pow(1.0 + monthlyRate, input.termMonths);
            monthlyPayment = input.principal * (monthlyRate * factor) / (factor - 1.0);
        }

        for (int month = 1; month <= input.termMonths; ++month) {
            double interest = balance * monthlyRate;
            double principalPart = monthlyPayment - interest;

            // Корректировка последнего платежа, чтобы остаток стал ровно 0
            if (month == input.termMonths) {
                principalPart = balance;
                monthlyPayment = principalPart + interest;
            }

            balance -= principalPart;
            if (balance < 0.01) {
                balance = 0.0;
            }

            PaymentRow row{
                month,
                roundMoney(monthlyPayment),
                roundMoney(principalPart),
                roundMoney(interest),
                roundMoney(balance)
            };
            result.schedule.push_back(row);
            totalPayment += row.payment;
        }
    } else {
        // Дифференцированный платёж: тело долга делится на равные части
        const double basePrincipalPart = input.principal / input.termMonths;

        for (int month = 1; month <= input.termMonths; ++month) {
            double interest = balance * monthlyRate;
            double principalPart = (month == input.termMonths) ? balance : basePrincipalPart;
            double payment = principalPart + interest;

            balance -= principalPart;
            if (balance < 0.01) {
                balance = 0.0;
            }

            PaymentRow row{
                month,
                roundMoney(payment),
                roundMoney(principalPart),
                roundMoney(interest),
                roundMoney(balance)
            };
            result.schedule.push_back(row);
            totalPayment += row.payment;
        }
    }

    result.firstMonthPayment = result.schedule.front().payment;
    result.lastMonthPayment = result.schedule.back().payment;
    result.totalPayment = roundMoney(totalPayment);
    result.totalOverpayment = roundMoney(result.totalPayment - input.principal);

    return result;
}

DepositResult calculateDeposit(const DepositInput& input) {
    validateDepositInput(input);

    const double rateFraction = input.annualRate / 100.0;
    const double years = static_cast<double>(input.termMonths) / 12.0;
    double finalAmount = 0.0;

    if (input.type == DepositType::Simple) {
        finalAmount = input.initialAmount * (1.0 + rateFraction * years);
    } else {
        // Ежемесячная капитализация
        const double monthlyRate = rateFraction / 12.0;
        finalAmount = input.initialAmount * std::pow(1.0 + monthlyRate, input.termMonths);
    }

    DepositResult result{};
    result.finalAmount = roundMoney(finalAmount);
    result.totalProfit = roundMoney(result.finalAmount - input.initialAmount);

    if (years > 0.0) {
        double rawEffective = ((finalAmount - input.initialAmount) / input.initialAmount) / years * 100.0;
        result.effectiveRate = roundMoney(rawEffective);
    } else {
        result.effectiveRate = 0.0;
    }

    return result;
}

void exportScheduleToCsv(const std::string& filePath, const LoanResult& result) {
    std::ofstream out(filePath);
    if (!out.is_open()) {
        throw std::runtime_error("Не удалось открыть файл для записи: " + filePath);
    }

    out << "Month;Payment;Principal;Interest;RemainingBalance\n";
    out << std::fixed << std::setprecision(2);

    for (const auto& row : result.schedule) {
        out << row.month << ";"
            << row.payment << ";"
            << row.principalPart << ";"
            << row.interestPart << ";"
            << row.remainingBalance << "\n";
    }
    out.close();
}

std::vector<LoanInput> loadLoanScenariosFromCsv(const std::string& filePath) {
    std::ifstream in(filePath);
    if (!in.is_open()) {
        throw std::runtime_error("Не удалось открыть файл для чтения: " + filePath);
    }

    std::vector<LoanInput> scenarios;
    std::string line;
    int lineNumber = 0;

    while (std::getline(in, line)) {
        ++lineNumber;
        if (line.empty() || lineNumber == 1) {
            continue; // Пропускаем заголовок и пустые строки
        }

        std::stringstream ss(line);
        std::string principalStr, rateStr, monthsStr, typeStr;

        if (!std::getline(ss, principalStr, ';') ||
            !std::getline(ss, rateStr, ';') ||
            !std::getline(ss, monthsStr, ';') ||
            !std::getline(ss, typeStr, ';')) {
            throw std::runtime_error("Некорректный формат CSV в строке " + std::to_string(lineNumber));
        }

        // Убираем возможный символ возврата каретки \r (Windows)
        if (!typeStr.empty() && typeStr.back() == '\r') {
            typeStr.pop_back();
        }

        LoanInput input{};
        try {
            input.principal = std::stod(principalStr);
            input.annualRate = std::stod(rateStr);
            input.termMonths = std::stoi(monthsStr);
        } catch (const std::exception&) {
            throw std::runtime_error("Ошибка преобразования чисел в строке " + std::to_string(lineNumber));
        }

        if (typeStr == "annuity") {
            input.type = LoanType::Annuity;
        } else if (typeStr == "differentiated") {
            input.type = LoanType::Differentiated;
        } else {
            throw std::runtime_error("Неизвестный тип кредита в строке " + std::to_string(lineNumber) + ": " + typeStr);
        }

        validateLoanInput(input);
        scenarios.push_back(input);
    }

    return scenarios;
}

}
