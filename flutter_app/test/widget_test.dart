import 'package:flutter_test/flutter_test.dart';
import 'package:fincalc_app/main.dart';

void main() {
  testWidgets('FinCalc UI smoke test: loan calculation', (WidgetTester tester) async {
    await tester.pumpWidget(const FinCalcApp());

    // Проверяем, что открылась вкладка кредита и есть кнопка расчёта
    expect(find.text('Кредит'), findsOneWidget);
    expect(find.text('Рассчитать кредит'), findsOneWidget);

    // Нажимаем на кнопку расчёта (поля уже заполнены тестовыми значениями)
    await tester.tap(find.text('Рассчитать кредит'));
    await tester.pump();

    // Проверяем, что появилась карточка с результатами
    expect(find.text('Результаты расчёта'), findsOneWidget);
  });
}