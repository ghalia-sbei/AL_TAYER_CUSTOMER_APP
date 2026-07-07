import 'package:al_tayer_customer_app/app/app.dart';
import 'package:al_tayer_customer_app/app/di/service_locator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(() async {
    await setupServiceLocator();
  });

  testWidgets('app loads onboarding screen', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    expect(find.text('كمّل'), findsOneWidget);
  });
}
