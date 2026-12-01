import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nevarapp/components/boton_primario.dart';
import 'package:nevarapp/models/cliente.dart';
import 'package:nevarapp/screens/login_screen.dart';
import 'package:nevarapp/screens/registro_screen.dart';
import 'package:nevarapp/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthService extends AuthService {
  final Future<Cliente> Function(String correo, String contrasena)? onSignIn;
  final Future<Cliente> Function({
    required String nombre,
    required String correo,
    required String contrasena,
  })? onSignUp;

  const _FakeAuthService({this.onSignIn, this.onSignUp});

  @override
  Future<Cliente> signIn(String correo, String contrasena) {
    return onSignIn!(correo, contrasena);
  }

  @override
  Future<Cliente> signUp({
    required String nombre,
    required String correo,
    required String contrasena,
  }) {
    return onSignUp!(nombre: nombre, correo: correo, contrasena: contrasena);
  }
}

void main() {
  group('LoginScreen', () {
    testWidgets('muestra error si los campos están vacíos', (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: LoginScreen(authService: const _FakeAuthService())),
      );

      await tester.tap(find.text('Entrar'));
      await tester.pump();

      expect(find.text('Escribe tu correo y tu contraseña'), findsOneWidget);
    });

    testWidgets('muestra mensaje de credenciales incorrectas y mantiene el correo', (
      tester,
    ) async {
      final auth = _FakeAuthService(
        onSignIn: (_, _) async =>
            throw const AuthException('Credenciales incorrectas'),
      );
      await tester.pumpWidget(MaterialApp(home: LoginScreen(authService: auth)));

      await tester.enterText(find.byType(TextField).at(0), 'ana@correo.com');
      await tester.enterText(find.byType(TextField).at(1), 'mala123');
      await tester.tap(find.text('Entrar'));
      await tester.pumpAndSettle();

      expect(find.text('Credenciales incorrectas'), findsOneWidget);
      expect(find.text('ana@correo.com'), findsOneWidget);
    });

    testWidgets('muestra estado cargando y error de conexión al fallar la red', (
      tester,
    ) async {
      final completer = Completer<Cliente>();
      final auth = _FakeAuthService(onSignIn: (_, _) => completer.future);
      await tester.pumpWidget(MaterialApp(home: LoginScreen(authService: auth)));

      await tester.enterText(find.byType(TextField).at(0), 'ana@correo.com');
      await tester.enterText(find.byType(TextField).at(1), 'clave123');
      await tester.tap(find.text('Entrar'));
      await tester.pump();

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Entrando...'), findsOneWidget);

      completer.completeError(const SocketException('Sin red'));
      await tester.pumpAndSettle();

      expect(
        find.text('Error de conexión. Verifica tu internet e intenta de nuevo.'),
        findsOneWidget,
      );
    });

    testWidgets('navega a /home con el Cliente al ingresar correctamente', (
      tester,
    ) async {
      Cliente? clienteRecibido;
      final auth = _FakeAuthService(
        onSignIn: (correo, _) async => Cliente(
          id: 'uuid-1',
          nombre: 'Ana Gómez',
          correo: correo,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: LoginScreen(authService: auth),
          routes: {
            '/home': (context) {
              clienteRecibido =
                  ModalRoute.of(context)?.settings.arguments as Cliente?;
              return const Scaffold(body: Text('Inicio'));
            },
          },
        ),
      );

      await tester.enterText(find.byType(TextField).at(0), ' ana@correo.com ');
      await tester.enterText(find.byType(TextField).at(1), 'clave123');
      await tester.tap(find.text('Entrar'));
      await tester.pumpAndSettle();

      expect(find.text('Inicio'), findsOneWidget);
      expect(clienteRecibido?.id, 'uuid-1');
      expect(clienteRecibido?.correo, 'ana@correo.com');
    });
  });

  group('RegistroScreen', () {
    testWidgets('valida campos vacíos antes de enviar', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: RegistroScreen(authService: const _FakeAuthService()),
        ),
      );

      await tester.tap(find.widgetWithText(BotonPrimario, 'Crear cuenta'));
      await tester.pump();

      expect(
        find.text('Completa nombre, correo y contraseña'),
        findsOneWidget,
      );
    });

    testWidgets('crea la cuenta y navega a /home con el Cliente', (
      tester,
    ) async {
      Cliente? clienteRecibido;
      final auth = _FakeAuthService(
        onSignUp: ({
          required String nombre,
          required String correo,
          required String contrasena,
        }) async {
          return Cliente(id: 'uuid-2', nombre: nombre, correo: correo);
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: RegistroScreen(authService: auth),
          routes: {
            '/home': (context) {
              clienteRecibido =
                  ModalRoute.of(context)?.settings.arguments as Cliente?;
              return const Scaffold(body: Text('Inicio'));
            },
          },
        ),
      );

      await tester.enterText(find.byType(TextField).at(0), 'Carlos Ruiz');
      await tester.enterText(find.byType(TextField).at(1), 'carlos@correo.com');
      await tester.enterText(find.byType(TextField).at(2), 'clave123');
      await tester.tap(find.widgetWithText(BotonPrimario, 'Crear cuenta'));
      await tester.pumpAndSettle();

      expect(find.text('Inicio'), findsOneWidget);
      expect(clienteRecibido?.id, 'uuid-2');
      expect(clienteRecibido?.nombre, 'Carlos Ruiz');
      expect(clienteRecibido?.correo, 'carlos@correo.com');
    });
  });
}
