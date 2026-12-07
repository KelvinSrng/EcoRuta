import 'package:intl/intl.dart';

const List<String> _mesesEs = <String>[
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

const List<String> _diasSemanaCapitalizados = <String>[
  'Lunes',
  'Martes',
  'Miércoles',
  'Jueves',
  'Viernes',
  'Sábado',
  'Domingo',
];

const List<String> _diasSemanaMinusculas = <String>[
  'lunes',
  'martes',
  'miércoles',
  'jueves',
  'viernes',
  'sábado',
  'domingo',
];

/// Loja (Ecuador continental) utiliza ECT (UTC-5) todo el año sin horario de verano.
DateTime aHoraLoja(DateTime instante) {
  return instante.toUtc().subtract(const Duration(hours: 5));
}

String nombreDiaSemana(int diaSemana) {
  if (diaSemana < 1 || diaSemana > 7) {
    return '';
  }
  return _diasSemanaCapitalizados[diaSemana - 1];
}

String nombreDiaSemanaMinuscula(int diaSemana) {
  if (diaSemana < 1 || diaSemana > 7) {
    return '';
  }
  return _diasSemanaMinusculas[diaSemana - 1];
}

String formatearFechaEs(DateTime fecha) {
  final DateTime local = fecha.toLocal();
  try {
    return DateFormat("d 'de' MMMM 'de' y", 'es_EC').format(local);
  } catch (_) {
    final String mes = _mesesEs[local.month - 1];
    return '${local.day} de $mes de ${local.year}';
  }
}

/// Formatea fecha y hora oficial en Loja (ECT UTC-5) sin depender de la zona horaria del teléfono.
String formatearFechaHoraLojaEs(DateTime instante) {
  final DateTime ect = aHoraLoja(instante);
  final String mes = _mesesEs[ect.month - 1];
  final String hora = ect.hour.toString().padLeft(2, '0');
  final String minuto = ect.minute.toString().padLeft(2, '0');
  return '${ect.day} de $mes de ${ect.year}, $hora:$minuto (hora de Loja)';
}
