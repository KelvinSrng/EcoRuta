import '../../../core/textos/textos_es.dart';

enum AnticipacionRecordatorio {
  min15(15, TextosEs.anticipacion15Min),
  min30(30, TextosEs.anticipacion30Min),
  h1(60, TextosEs.anticipacion1Hora),
  h2(120, TextosEs.anticipacion2Horas);

  const AnticipacionRecordatorio(this.minutos, this.etiqueta);

  final int minutos;
  final String etiqueta;

  static AnticipacionRecordatorio? desdeMinutos(int minutos) {
    for (final AnticipacionRecordatorio opcion in values) {
      if (opcion.minutos == minutos) {
        return opcion;
      }
    }
    return null;
  }
}
