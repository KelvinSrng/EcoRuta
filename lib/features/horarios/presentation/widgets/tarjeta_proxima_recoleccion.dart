import 'package:flutter/material.dart';

import '../../../../core/fecha/formato_fecha.dart';
import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';
import '../../domain/proxima_recoleccion.dart';
import '../../domain/turno_recoleccion.dart';
import 'badge_funda.dart';

class TarjetaProximaRecoleccion extends StatelessWidget {
  const TarjetaProximaRecoleccion({
    super.key,
    required this.proxima,
    this.ahoraUtc,
    this.onConsultarFunda,
  });

  final ProximaRecoleccion proxima;
  final DateTime? ahoraUtc;
  final void Function(String? claveColorFunda, String nombreFunda)?
      onConsultarFunda;

  String? _calcularCuentaRegresiva() {
    final DateTime? refUtc = ahoraUtc;
    final TurnoRecoleccion turno = proxima.turno;
    if (refUtc == null ||
        turno.horaInicioEstimada == null ||
        turno.horaFinEstimada == null) {
      return null;
    }
    final DateTime ect = aHoraLoja(refUtc);
    final int minAhora = ect.hour * 60 + ect.minute;
    final int minInicio = turno.horaInicioEstimada!.enMinutos;
    final int minFin = turno.horaFinEstimada!.enMinutos;
    if (proxima.diasRestantes == 0 &&
        minAhora >= minInicio &&
        minAhora <= minFin) {
      return TextosEs.enCursoAhora;
    }
    final int deltaMin =
        (proxima.diasRestantes * 24 * 60) + (minInicio - minAhora);
    if (deltaMin <= 0) {
      return null;
    }
    final int dias = deltaMin ~/ (24 * 60);
    final int horas = (deltaMin % (24 * 60)) ~/ 60;
    final int mins = deltaMin % 60;
    if (dias >= 2) {
      return 'En $dias días';
    }
    if (dias == 1) {
      return horas > 0 ? 'En 1 día y $horas h' : 'En 24 h';
    }
    if (horas > 0) {
      return mins > 0 ? 'En $horas h $mins min' : 'En $horas h';
    }
    return 'En $mins min';
  }

  @override
  Widget build(BuildContext context) {
    final TurnoRecoleccion turno = proxima.turno;
    final String? cuentaRegresiva = _calcularCuentaRegresiva();
    final String textoHorario = turno.tieneVentanaHoraria
        ? TextosEs.horarioEstimadoRango(
            turno.horaInicioEstimada!.formatear(),
            turno.horaFinEstimada!.formatear(),
          )
        : TextosEs.horarioEstimadoNoDisponible;

    return Semantics(
      container: true,
      child: Card(
        key: const Key('tarjeta_proxima_recoleccion'),
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    TextosEs.proximaRecoleccionTitulo,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: ColoresEstado.verdeConfirmadoFondo,
                      border:
                          Border.all(color: ColoresEstado.verdeConfirmadoBorde),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.event_available,
                          size: 16,
                          color: ColoresEstado.verdeConfirmadoTexto,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          proxima.etiquetaDia,
                          key: const Key('etiqueta_dia_proxima'),
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: ColoresEstado.verdeConfirmadoTexto,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  if (cuentaRegresiva != null)
                    Container(
                      key: const Key('etiqueta_cuenta_regresiva_proxima'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ColoresMarca.verdeSuaveFondo,
                        border: Border.all(color: ColoresMarca.verdeSuaveBorde),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        cuentaRegresiva,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: ColoresMarca.verdeBosqueOscuro,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              BadgeFunda(
                key: const Key('badge_funda_proxima'),
                nombreFunda: turno.nombreFunda,
                claveColorFunda: turno.claveColorFunda,
                onTap: (onConsultarFunda != null &&
                        turno.nombreFunda != null &&
                        turno.nombreFunda!.trim().isNotEmpty)
                    ? () => onConsultarFunda!(
                          turno.claveColorFunda,
                          turno.nombreFunda!.trim(),
                        )
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(Icons.schedule, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      textoHorario,
                      key: const Key('texto_horario_proximo'),
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
              if (turno.nota != null &&
                  turno.nota!.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  turno.nota!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 10),
              Text(
                TextosEs.notaEstimacionReferencial,
                key: const Key('nota_estimacion_referencial'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
