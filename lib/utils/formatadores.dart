String formatarMoeda(double valor) {
  final sinal = valor < 0 ? '-' : '';
  final numero = valor.abs().toStringAsFixed(2).replaceAll('.', ',');
  return '${sinal}R\$ $numero';
}

String formatarData(DateTime data) {
  final dia = data.day.toString().padLeft(2, '0');
  final mes = data.month.toString().padLeft(2, '0');
  return '$dia/$mes/${data.year}';
}

String formatarHora(DateTime data) {
  final hora = data.hour.toString().padLeft(2, '0');
  final minuto = data.minute.toString().padLeft(2, '0');
  return '$hora:$minuto';
}
