import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nevarapp/components/encabezado_perfil.dart';
import 'package:nevarapp/models/cliente.dart';

void main() {
  const cliente = Cliente(id: 'uuid-1', nombre: 'Ana', correo: 'ana@correo.com');

  Widget montar(EncabezadoPerfil encabezado) {
    return MaterialApp(home: Scaffold(body: encabezado));
  }

  testWidgets('sin foto muestra la inicial y permite cambiarla', (tester) async {
    var toques = 0;
    await tester.pumpWidget(
      montar(EncabezadoPerfil(cliente: cliente, onCambiarFoto: () => toques++)),
    );

    expect(find.text('A'), findsOneWidget);
    await tester.tap(find.text('Cambiar foto'));
    expect(toques, 1);
  });

  testWidgets('mientras sube muestra carga y no admite otro toque', (
    tester,
  ) async {
    var toques = 0;
    await tester.pumpWidget(
      montar(
        EncabezadoPerfil(
          cliente: cliente,
          cargandoFoto: true,
          onCambiarFoto: () => toques++,
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('Subiendo...'));
    expect(toques, 0);
  });
}
