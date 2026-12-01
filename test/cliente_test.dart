import 'package:flutter_test/flutter_test.dart';
import 'package:nevarapp/models/cliente.dart';

void main() {
  group('Cliente', () {
    test('fromMap lee las columnas de public.clientes incluyendo foto_url nula', () {
      final cliente = Cliente.fromMap({
        'id': 'uuid-123',
        'nombre': 'Ana Gómez',
        'correo': 'ana@correo.com',
        'foto_url': null,
      });

      expect(cliente.id, 'uuid-123');
      expect(cliente.nombre, 'Ana Gómez');
      expect(cliente.correo, 'ana@correo.com');
      expect(cliente.fotoUrl, isNull);
    });

    test('toMap serializa con nombres de columna de Postgres', () {
      const cliente = Cliente(
        id: 'uuid-123',
        nombre: 'Ana Gómez',
        correo: 'ana@correo.com',
        fotoUrl: 'uuid-123/avatar.jpg',
      );

      expect(cliente.toMap(), {
        'id': 'uuid-123',
        'nombre': 'Ana Gómez',
        'correo': 'ana@correo.com',
        'foto_url': 'uuid-123/avatar.jpg',
      });
    });

    test('copyWith conserva valores existentes y reemplaza los indicados', () {
      const original = Cliente(
        id: 'uuid-123',
        nombre: 'Ana Gómez',
        correo: 'ana@correo.com',
      );

      final actualizado = original.copyWith(
        nombre: 'Ana M. Gómez',
        fotoUrl: 'uuid-123/foto.jpg',
      );

      expect(actualizado.id, 'uuid-123');
      expect(actualizado.nombre, 'Ana M. Gómez');
      expect(actualizado.correo, 'ana@correo.com');
      expect(actualizado.fotoUrl, 'uuid-123/foto.jpg');
    });
  });
}
