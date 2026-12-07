import 'configuracion_recordatorios.dart';

abstract interface class PreferenciaRecordatoriosStore {
  Future<ConfiguracionRecordatorios?> leer();
  Future<void> guardar(ConfiguracionRecordatorios configuracion);
  Future<void> borrar();
}
