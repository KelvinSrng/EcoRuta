import '../../barrios/domain/barrio.dart';
import '../../barrios/domain/fiabilidad.dart';
import 'guia_funda.dart';
import 'residuo_clasificado.dart';

const Duration umbralVigenciaGuia = Duration(days: 90);
const Duration _toleranciaFechaFuturaGuia = Duration(days: 1);

Fiabilidad evaluarFiabilidadCategoria(
  GuiaFunda categoria,
  DateTime ahoraUtc,
) {
  // Regla Q2: prioridad 1 para registros pendientes de confirmación municipal.
  if (categoria.estadoConfirmacion != EstadoConfirmacion.confirmado) {
    return Fiabilidad.noConfirmado;
  }

  final String? fuente = categoria.fuente?.trim();
  final DateTime? actualizadoEl = categoria.actualizadoEl;
  final bool listasIncompletas = categoria.esManejoEspecial
      ? categoria.residuosIncluidos.isEmpty
      : (categoria.residuosIncluidos.isEmpty ||
          categoria.residuosExcluidos.isEmpty);

  if (fuente == null ||
      fuente.isEmpty ||
      actualizadoEl == null ||
      listasIncompletas) {
    return Fiabilidad.incompleto;
  }

  final DateTime ahora = ahoraUtc.toUtc();
  final DateTime actualizado = actualizadoEl.toUtc();
  if (actualizado.isAfter(ahora.add(_toleranciaFechaFuturaGuia))) {
    return Fiabilidad.incompleto;
  }

  if (ahora.difference(actualizado) > umbralVigenciaGuia) {
    return Fiabilidad.vencido;
  }

  return Fiabilidad.vigente;
}

Fiabilidad evaluarFiabilidadResiduo(
  ResiduoClasificado residuo,
  DateTime ahoraUtc, {
  GuiaFunda? categoriaVinculada,
}) {
  if (residuo.estadoConfirmacion != EstadoConfirmacion.confirmado ||
      residuo.disposicion == DisposicionResiduo.sinClasificacionConfirmada ||
      categoriaVinculada?.estadoConfirmacion ==
          EstadoConfirmacion.noConfirmado) {
    return Fiabilidad.noConfirmado;
  }

  final String? fuente = residuo.fuente?.trim();
  final DateTime? actualizadoEl = residuo.actualizadoEl;
  final String? fundaEfectiva =
      (categoriaVinculada?.nombreFunda.trim().isNotEmpty ?? false)
          ? categoriaVinculada!.nombreFunda.trim()
          : residuo.nombreFunda?.trim();
  final bool faltaFunda = residuo.disposicion == DisposicionResiduo.enFunda &&
      (fundaEfectiva == null || fundaEfectiva.isEmpty);

  if (fuente == null || fuente.isEmpty || actualizadoEl == null || faltaFunda) {
    return Fiabilidad.incompleto;
  }

  final DateTime ahora = ahoraUtc.toUtc();
  final DateTime actualizado = actualizadoEl.toUtc();
  if (actualizado.isAfter(ahora.add(_toleranciaFechaFuturaGuia))) {
    return Fiabilidad.incompleto;
  }

  if (ahora.difference(actualizado) > umbralVigenciaGuia) {
    return Fiabilidad.vencido;
  }

  return Fiabilidad.vigente;
}

Fiabilidad combinarFiabilidadGuia(Iterable<Fiabilidad> estados) {
  Fiabilidad peor = Fiabilidad.vigente;
  for (final Fiabilidad estado in estados) {
    if (_rangoFiabilidad(estado) < _rangoFiabilidad(peor)) {
      peor = estado;
    }
  }
  return peor;
}

int _rangoFiabilidad(Fiabilidad estado) {
  return switch (estado) {
    Fiabilidad.incompleto => 0,
    Fiabilidad.noConfirmado => 1,
    Fiabilidad.vencido => 2,
    Fiabilidad.vigente => 3,
  };
}
