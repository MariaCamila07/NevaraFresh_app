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

void main() {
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
