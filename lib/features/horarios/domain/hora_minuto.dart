class HoraMinuto implements Comparable<HoraMinuto> {
  const HoraMinuto({
    required this.hora,
    required this.minuto,
  })  : assert(hora >= 0 && hora <= 23),
        assert(minuto >= 0 && minuto <= 59);

  final int hora;
  final int minuto;

  int get enMinutos => hora * 60 + minuto;

  String formatear() {
    final String hh = hora.toString().padLeft(2, '0');
    final String mm = minuto.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  static final RegExp _patron = RegExp(r'^([01]?\d|2[0-3]):([0-5]\d)$');

  static HoraMinuto? parsear(String? entrada) {
    if (entrada == null) {
      return null;
    }
    final String limpio = entrada.trim();
    final RegExpMatch? match = _patron.firstMatch(limpio);
    if (match == null) {
      return null;
    }
    final int? h = int.tryParse(match.group(1)!);
    final int? m = int.tryParse(match.group(2)!);
    if (h == null || m == null) {
      return null;
    }
    return HoraMinuto(hora: h, minuto: m);
  }

  @override
  int compareTo(HoraMinuto other) => enMinutos.compareTo(other.enMinutos);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is HoraMinuto && other.hora == hora && other.minuto == minuto;
  }

  @override
  int get hashCode => Object.hash(hora, minuto);
}
