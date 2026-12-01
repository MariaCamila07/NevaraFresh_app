import 'package:flutter/material.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/screens/agregar_direccion_screen.dart';
import 'package:nevarapp/screens/carrito_screen.dart';
import 'package:nevarapp/screens/direcciones_screen.dart';
import 'package:nevarapp/screens/galeria_screen.dart';
import 'package:nevarapp/screens/home_screen.dart';
import 'package:nevarapp/screens/login_screen.dart';
import 'package:nevarapp/screens/pedido_confirmado_screen.dart';
import 'package:nevarapp/screens/pedido_detalle_screen.dart';
import 'package:nevarapp/screens/producto_detalle_screen.dart';
import 'package:nevarapp/screens/registro_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _supabasePublishableKey = String.fromEnvironment(
  'SUPABASE_PUBLISHABLE_KEY',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (_supabaseUrl.isEmpty || _supabasePublishableKey.isEmpty) {
    throw StateError(
      'Faltan las variables --dart-define: SUPABASE_URL y SUPABASE_PUBLISHABLE_KEY.',
    );
  }
  await Supabase.initialize(
    url: _supabaseUrl,
    publishableKey: _supabasePublishableKey,
  );
  runApp(const App());
}

/// Root of the app, with the route table.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NevaraFresh',
      theme: crearTema(),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/registro': (context) => const RegistroScreen(),
        '/home': (context) => const HomeScreen(),
        '/producto': (context) => const ProductoDetalleScreen(),
        '/carrito': (context) => const CarritoScreen(),
        '/direcciones': (context) => const DireccionesScreen(),
        '/agregar-direccion': (context) => const AgregarDireccionScreen(),
        '/confirmado': (context) => const PedidoConfirmadoScreen(),
        '/pedido': (context) => const PedidoDetalleScreen(),
        '/galeria': (context) => const GaleriaScreen(),
      },
    );
  }
}
