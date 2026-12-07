import 'package:flutter/material.dart';

import '../../../../core/fecha/formato_fecha.dart';
import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';
import '../../../horarios/presentation/widgets/badge_funda.dart';
import '../../domain/turno_programable.dart';

String formatearDiaYHoraAviso(TurnoProgramable turno) {
  final String diaAviso = nombreDiaSemana(turno.diaSemanaAviso);
  final String horaAviso = turno.horaAviso.formatear();
  return '$diaAviso $horaAviso';
}

class TarjetaProximoAviso extends StatelessWidget {
  const TarjetaProximoAviso({
    super.key,
    required this.turno,
    required this.esActivo,
  });

  final TurnoProgramable turno;
  final bool esActivo;

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final String diaRecoleccion = nombreDiaSemana(turno.diaSemanaRecoleccion);
    final String textoAviso = formatearDiaYHoraAviso(turno);
    final String rangoEstimado = TextosEs.horarioEstimadoRango(
      turno.horaInicioEstimada.formatear(),
      turno.horaFinEstimada.formatear(),
    );

    return Card(
      key: const Key('tarjeta_proximo_aviso'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  esActivo
                      ? Icons.notifications_active
                      : Icons.notifications_none_outlined,
                  color: esActivo
                      ? ColoresEstado.verdeConfirmadoTexto
                      : ColoresEstado.grisCacheTexto,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    TextosEs.proximoAvisoLabel(textoAviso),
                    style: tema.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            BadgeFunda(
              nombreFunda: turno.nombreFunda,
              claveColorFunda: turno.claveColorFunda,
            ),
            const SizedBox(height: 10),
            Text(
              'Recolección: $diaRecoleccion · $rangoEstimado',
              style: tema.textTheme.bodyMedium,
            ),
            if (turno.cruzaMedianoche) ...<Widget>[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(
                    Icons.nights_stay_outlined,
                    size: 18,
                    color: ColoresEstado.grisCacheTexto,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      TextosEs.recordatoriosAvisoCruceMedianoche,
                      style: tema.textTheme.bodySmall?.copyWith(
                        color: ColoresEstado.grisCacheTexto,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Text(
              TextosEs.notaEstimacionReferencial,
              style: tema.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
