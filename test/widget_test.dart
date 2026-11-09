import 'package:flutter_test/flutter_test.dart';
import 'package:nevarapp/main.dart';

void main() {
  testWidgets('La app abre en la pantalla de entrar', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    expect(find.text('NevaraFresh'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
  });
}
