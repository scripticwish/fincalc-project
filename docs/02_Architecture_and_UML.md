# Этап 2. Проектирование и архитектура модулей

## 1. Архитектура системы
Проект построен по принципу **разделения ответственности (Separation of Concerns)**:
1. **Слой моделей данных (Models):** чистые структуры (`LoanInput`, `LoanResult`, `PaymentRow`, `DepositInput`, `DepositResult`), не содержащие логики интерфейса.
2. **Слой бизнес-логики (Core):** функции валидации, математические расчёты и форматирование CSV. Реализован идентично в двух технологических стеках:
   * `cpp_core/src/finance_core.cpp` (C++17)
   * `flutter_app/lib/core/finance_calculator.dart` (Dart)
3. **Слой представления / ввода-вывода (Presentation / IO):**
   * В C++ — консольный клиент `main.cpp` и работа с файловой системой (`std::fstream`).
   * В Flutter — графический интерфейс `main.dart` (Material 3: вкладки Кредит/Вклад, таблица `DataTable`, копирование CSV).
4. **Слой тестирования (Tests):** изолированные unit-тесты (`GoogleTest` и `flutter_test`), проверяющие только слой Core.

## 2. UML-диаграммы (PlantUML)
Исходные файлы диаграмм находятся в папке `docs/uml/`:
* `use_case.puml` — диаграмма прецедентов (Use Case).
* `class_diagram.puml` — диаграмма классов и структур данных (Class Diagram).
* `sequence_diagram.puml` — диаграмма последовательности для сценария расчёта кредита (Sequence Diagram).

