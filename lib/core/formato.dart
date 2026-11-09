/// 8900.0 -> "$8.900"
String formatoPrecio(double valor) {
  final digitos = valor.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digitos.length; i++) {
    if (i > 0 && (digitos.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digitos[i]);
  }
  return '\$${buffer.toString()}';
}

String formatoHora(DateTime fecha) {
  final h = fecha.hour.toString().padLeft(2, '0');
  final m = fecha.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

String formatoFecha(DateTime fecha) {
  return '${fecha.day}/${fecha.month}/${fecha.year}';
}
