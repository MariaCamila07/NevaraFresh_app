import 'package:flutter_test/flutter_test.dart';
import 'package:nevarapp/main.dart';
import 'package:nevarapp/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _SinSesion extends AuthService {
  const _SinSesion();

  @override
  User? get usuarioActual => null;
}

void main() {
  testWidgets('La app abre en la pantalla de entrar', (WidgetTester tester) async {
    await tester.pumpWidget(const App(authService: _SinSesion()));
    expect(find.text('NevaraFresh'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
  });
}
