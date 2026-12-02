# FinCalc — Финансовый калькулятор (C++17 + Dart / Flutter)

Учебный командный проект по курсу **«Программная инженерия» (4 курс)**, демонстрирующий полный цикл разработки ПО: от сбора требований и UML-проектирования до реализации ядра на C++, портирования на Dart/Flutter, модульного тестирования и публикации релиза через GitHub.

## Команда и распределение задач
* **Николаева Алиса:** Сбор требований (SRS), UML-диаграммы, ядро бизнес-логики на C++17 и тесты GoogleTest.
* **Вагин Дмитрий:** Портирование логики на Dart, модульные тесты `flutter_test`, сравнение C++ vs Dart, отчёт о дефектах.
* **Шалагина Марина:** Графический интерфейс на Flutter.

## Структура репозитория

```text
fincalc_project/
├── .gitignore                         # Исключение временных файлов сборки CMake и Flutter
├── README.md                          # Описание проекта и инструкции по запуску
├── cpp_core/                          # Этап 3 и 5: Ядро на C++17 + GoogleTest
│   ├── CMakeLists.txt
│   ├── include/finance_core.hpp
│   ├── src/finance_core.cpp           # Бизнес-логика 
│   ├── src/main.cpp                   # Консольное демо + работа с CSV
│   ├── tests/test_finance_core.cpp    # Unit-тесты (GoogleTest)
│   └── data/sample_scenarios.csv      # Пример входного CSV
├── flutter_app/                       # Этап 4 и 5: Порт на Dart + UI на Flutter
│   ├── pubspec.yaml
│   ├── lib/models/finance_models.dart
│   ├── lib/core/finance_calculator.dart
│   ├── lib/main.dart                  # Графический интерфейс 
│   └── test/finance_calculator_test.dart # Unit-тесты (flutter_test)
└── docs/                             
    ├── 01_SRS_Requirements.md
    ├── 02_Architecture_and_UML.md
    ├── 03_Cpp_vs_Dart_Comparison.md
    ├── 04_Test_and_Defect_Report.md
    └── uml/
        ├── use_case.puml
        ├── class_diagram.puml
        └── sequence_diagram.puml
```

## Быстрый запуск

### 1. Сборка и тестирование C++ ядра
```bash
cd cpp_core
cmake -B build
cmake --build build
ctest --test-dir build -C Debug --output-on-failure # Google Test, вместо Debug - Release (если сборка в Release)

# Изменение кодировки консоли на UTF-8 (чтобы кириллица отображалась корректно)
chcp 65001
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8*
[Console]::OutputEncoding.WebName
```
Запуск демо-программы:
* Windows (Visual Studio): `.\build\Debug\fincalc_cli.exe`
* Linux / macOS / MinGW: `./build/fincalc_cli`

### 2. Запуск Flutter-приложения и Dart-тестов
```bash
cd flutter_app
flutter create .        # сгенерирует платформенные папки (windows/android/web), не трогая lib/ и test/
flutter pub get
flutter test            # запуск unit-тестов на Dart
flutter run -d Edge     # запуск приложения (Windows / Edge / Android)
```
