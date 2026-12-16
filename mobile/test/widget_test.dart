import 'package:flutter_test/flutter_test.dart';
import 'package:cyberx_pro/main.dart';

void main() {
  testWidgets('shows Arabic dashboard and ten modules', (tester) async {
    await tester.pumpWidget(const CyberXProApp());
    expect(find.text('CyberX Pro'), findsOneWidget);
    expect(find.text('وحدات التقييم'), findsOneWidget);
    expect(find.text('10 وحدات'), findsOneWidget);
    expect(find.text('إدارة التفويضات'), findsNothing);
  });

  testWidgets('opens authorization manager', (tester) async {
    await tester.pumpWidget(const CyberXProApp());
    await tester.tap(find.text('التفويضات'));
    await tester.pumpAndSettle();
    expect(find.text('إدارة التفويضات'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('تسجيل التفويض'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('تسجيل التفويض'), findsOneWidget);
  });
}
