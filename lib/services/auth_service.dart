import 'package:nevarapp/models/cliente.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Servicio de autenticación y perfil del cliente en Supabase.
class AuthService {
  final SupabaseClient? _injectedClient;

  const AuthService([this._injectedClient]);

  SupabaseClient get _client => _injectedClient ?? Supabase.instance.client;

  /// Usuario actualmente autenticado en Supabase Auth, o `null` si no hay sesión.
  User? get usuarioActual => _client.auth.currentUser;

  /// Inicia sesión con correo y contraseña y carga el perfil desde `public.clientes`.
  Future<Cliente> signIn(String correo, String contrasena) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: correo,
        password: contrasena,
      );
      final user = response.user;
      if (user == null) {
        throw const AuthException('No se pudo iniciar sesión.');
      }
      final perfil = await obtenerPerfil(user.id);
      if (perfil == null) {
        throw const AuthException('No se encontró el perfil del cliente.');
      }
      return perfil;
    } on AuthException catch (e) {
      throw _mapearAuthException(e);
    }
  }

  /// Crea la cuenta en Supabase Auth, obtiene su `uuid` e inserta en `public.clientes`.
  Future<Cliente> signUp({
    required String nombre,
    required String correo,
    required String contrasena,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: correo,
        password: contrasena,
      );
      final user = response.user;
      if (user == null) {
        throw const AuthException('No se pudo crear la cuenta.');
      }
      final cliente = Cliente(
        id: user.id,
        nombre: nombre,
        correo: correo,
      );
      await _client.from('clientes').insert(cliente.toMap());
      return cliente;
    } on AuthException catch (e) {
      throw _mapearAuthException(e);
    }
  }

  /// Cierra la sesión activa en Supabase Auth.
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  /// Consulta el perfil de un cliente en `public.clientes` por su `id` (`uuid`).
  Future<Cliente?> obtenerPerfil(String id) async {
    final data = await _client
        .from('clientes')
        .select()
        .eq('id', id)
        .maybeSingle();
    if (data == null) {
      return null;
    }
    return Cliente.fromMap(data);
  }

  /// Devuelve un mensaje legible para errores de autenticación o red.
  static String mensajeError(Object error) {
    if (error is AuthException) {
      return error.message;
    }
    if (error is PostgrestException) {
      return 'No se pudo guardar tu perfil. Intenta de nuevo.';
    }
    return 'Error de conexión. Verifica tu internet e intenta de nuevo.';
  }

  AuthException _mapearAuthException(AuthException e) {
    final code = e.code?.toLowerCase();
    final msg = e.message.toLowerCase();
    if (code == 'invalid_credentials' ||
        msg.contains('invalid login credentials')) {
      return const AuthException('Credenciales incorrectas');
    }
    if (code == 'user_already_exists' ||
        msg.contains('user already registered')) {
      return const AuthException('Este correo ya está registrado');
    }
    if (code == 'weak_password' || msg.contains('at least')) {
      return const AuthException(
        'La contraseña debe tener al menos 6 caracteres',
      );
    }
    if (msg.contains('unable to validate email') ||
        msg.contains('invalid email')) {
      return const AuthException('Ingresa un correo electrónico válido');
    }
    return e;
  }
}
