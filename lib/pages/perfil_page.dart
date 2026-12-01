import 'package:flutter/material.dart';
import 'package:nevarapp/components/aviso_disponibilidad_tile.dart';
import 'package:nevarapp/components/boton_primario.dart';
import 'package:nevarapp/components/boton_secundario.dart';
import 'package:nevarapp/components/direccion_tile.dart';
import 'package:nevarapp/components/encabezado_perfil.dart';
import 'package:nevarapp/components/estado_vista.dart';
import 'package:nevarapp/components/seccion_titulo.dart';
import 'package:nevarapp/core/calculos.dart';
import 'package:nevarapp/models/aviso_disponibilidad.dart';
import 'package:nevarapp/models/cliente.dart';
import 'package:nevarapp/models/direccion.dart';
import 'package:nevarapp/models/producto.dart';

/// Perfil: datos del cliente, direcciones, avisos y cerrar sesión.
class PerfilPage extends StatelessWidget {
  final Cliente cliente;
  final String? fotoUrl;
  final bool cargandoFoto;
  final Function() onCambiarFoto;
  final List<Direccion> direcciones;
  final String? direccionId;
  final List<AvisoDisponibilidad> avisos;
  final List<Producto> productos;
  final Function(String) onSeleccionarDireccion;
  final Function(String) onEliminarDireccion;
  final Function() onAgregarDireccion;
  final Function(AvisoDisponibilidad) onQuitarAviso;
  final Function() onGaleria;
  final Function() onCerrarSesion;

  const PerfilPage({
    super.key,
    required this.cliente,
    required this.fotoUrl,
    required this.cargandoFoto,
    required this.onCambiarFoto,
    required this.direcciones,
    required this.direccionId,
    required this.avisos,
    required this.productos,
    required this.onSeleccionarDireccion,
    required this.onEliminarDireccion,
    required this.onAgregarDireccion,
    required this.onQuitarAviso,
    required this.onGaleria,
    required this.onCerrarSesion,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          EncabezadoPerfil(
            cliente: cliente,
            fotoUrl: fotoUrl,
            cargandoFoto: cargandoFoto,
            onCambiarFoto: onCambiarFoto,
          ),
          const SeccionTitulo(titulo: 'Mis direcciones'),
          if (direcciones.isEmpty)
            const EstadoVista(tipo: 'vacio', mensaje: 'Aún no tienes direcciones')
          else
            for (final direccion in direcciones)
              DireccionTile(
                direccion: direccion,
                seleccionada: direccion.id == direccionId,
                onTap: () => onSeleccionarDireccion(direccion.id),
                onEliminar: () => onEliminarDireccion(direccion.id),
              ),
          BotonSecundario(
            texto: 'Agregar dirección',
            icono: Icons.add_location_alt_outlined,
            onPressed: () => onAgregarDireccion(),
          ),
          const SeccionTitulo(
            titulo: 'Avisos de disponibilidad',
            subtitulo: 'Te avisamos cuando vuelvan',
          ),
          if (avisos.isEmpty)
            const EstadoVista(tipo: 'vacio', mensaje: 'No tienes avisos activos')
          else
            for (final aviso in avisos)
              AvisoDisponibilidadTile(
                aviso: aviso,
                producto: buscarProducto(productos, aviso.productoId),
                onQuitar: () => onQuitarAviso(aviso),
              ),
          const SizedBox(height: 16),
          BotonSecundario(
            texto: 'Galería de componentes',
            icono: Icons.widgets_outlined,
            onPressed: () => onGaleria(),
          ),
          const SizedBox(height: 8),
          BotonPrimario(
            texto: 'Cerrar sesión',
            icono: Icons.logout,
            onPressed: () => onCerrarSesion(),
          ),
        ],
      ),
    );
  }
}
