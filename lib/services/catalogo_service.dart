import 'package:nevarapp/models/categoria.dart';
import 'package:nevarapp/models/producto.dart';
import 'package:nevarapp/models/promocion.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Servicio para consultar categorías, productos, promociones y avisos en Supabase.
class CatalogoService {
  final SupabaseClient? _injectedClient;

  const CatalogoService([this._injectedClient]);

  SupabaseClient get _client => _injectedClient ?? Supabase.instance.client;

  /// Consulta las categorías de `public.categorias` ordenadas por nombre.
  Future<List<Categoria>> obtenerCategorias() async {
    final rows = await _client.from('categorias').select().order('nombre');
    return rows.map(Categoria.fromMap).toList();
  }

  /// Consulta los productos de `public.productos` ordenados por nombre.
  Future<List<Producto>> obtenerProductos() async {
    final rows = await _client.from('productos').select().order('nombre');
    return rows.map(Producto.fromMap).toList();
  }

  /// Consulta las promociones de `public.promociones`.
  Future<List<Promocion>> obtenerPromociones() async {
    final rows = await _client.from('promociones').select();
    return rows.map(Promocion.fromMap).toList();
  }

  /// URL pública de una imagen guardada en el bucket `productos`, o `null` si no hay ruta.
  String? urlImagenProducto(String? ruta) {
    if (ruta == null) {
      return null;
    }
    final limpia = ruta.trim();
    if (limpia.isEmpty) {
      return null;
    }
    return _client.storage.from('productos').getPublicUrl(limpia);
  }

  /// `true` si `imagen` es una ruta de archivo (por ejemplo `fresa.jpg`) y no un emoji.
  static bool esArchivoImagen(String? imagen) {
    final valor = (imagen ?? '').trim().toLowerCase();
    return valor.endsWith('.jpg') ||
        valor.endsWith('.jpeg') ||
        valor.endsWith('.png') ||
        valor.endsWith('.webp') ||
        valor.endsWith('.gif');
  }

  /// Devuelve un mensaje legible para errores al consultar el catálogo.
  static String mensajeError(Object error) {
    if (error is PostgrestException) {
      return 'No se pudo cargar el catálogo. Intenta de nuevo.';
    }
    if (error is StorageException) {
      return 'No se pudo obtener la imagen del producto.';
    }
    return 'Error de conexión. Verifica tu internet e intenta de nuevo.';
  }
}
