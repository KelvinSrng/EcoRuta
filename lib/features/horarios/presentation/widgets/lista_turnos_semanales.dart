import 'package:flutter/material.dart';

import '../../../../core/fecha/formato_fecha.dart';
import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';
import '../../domain/proxima_recoleccion.dart';
import '../../domain/turno_recoleccion.dart';
import 'badge_funda.dart';
import 'visual_funda.dart';

class ListaTurnosSemanales extends StatelessWidget {
  const ListaTurnosSemanales({
    super.key,
    required this.turnos,
    this.onConsultarFunda,
  });

  final List<TurnoConEstado> turnos;
  final void Function(String? claveColorFunda, String nombreFunda)?
      onConsultarFunda;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('lista_turnos_semanales'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          TextosEs.calendarioSemanalTitulo,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 10),
        _TiraSemanalVisual(turnos: turnos),
        const SizedBox(height: 12),
        for (int i = 0; i < turnos.length; i++) ...<Widget>[
          _TarjetaTurno(
            turnoConEstado: turnos[i],
            onConsultarFunda: onConsultarFunda,
          ),
          if (i < turnos.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _TiraSemanalVisual extends StatelessWidget {
  const _TiraSemanalVisual({required this.turnos});

  final List<TurnoConEstado> turnos;

  static const List<String> _iniciales = <String>[
    'Lun',
    'Mar',
    'Mié',
    'Jue',
    'Vie',
    'Sáb',
    'Dom',
  ];

  @override
  Widget build(BuildContext context) {
    final Map<int, TurnoConEstado> porDia = <int, TurnoConEstado>{};
    for (final TurnoConEstado item in turnos) {
      porDia.putIfAbsent(item.turno.diaSemana, () => item);
    }

    return Card(
      key: const Key('tira_semanal_horarios'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              TextosEs.resumenSemanalVisualTitulo,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: ColoresMarca.textoSecundario,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (int dia = 1; dia <= 7; dia++)
                  _PastillaDiaSemana(
                    etiqueta: _iniciales[dia - 1],
                    turno: porDia[dia],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PastillaDiaSemana extends StatelessWidget {
  const _PastillaDiaSemana({
    required this.etiqueta,
    required this.turno,
  });

  final String etiqueta;
  final TurnoConEstado? turno;

  @override
  Widget build(BuildContext context) {
    final TurnoConEstado? activo = turno;
    if (activo == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: ColoresMarca.fondoLienzo,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: ColoresMarca.bordeTarjeta),
        ),
        child: Text(
          etiqueta,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: ColoresMarca.textoSecundario,
              ),
        ),
      );
    }

    final VisualFunda visual = resolverVisualFunda(
      nombreFunda: activo.turno.nombreFunda,
      claveColorFunda: activo.turno.claveColorFunda,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: visual.colorFondo,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: activo.esHoy ? ColoresMarca.verdeBosque : visual.colorBorde,
          width: activo.esHoy ? 1.8 : 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(visual.icono, size: 14, color: visual.colorTexto),
          const SizedBox(width: 4),
          Text(
            etiqueta,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: visual.colorTexto,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaTurno extends StatelessWidget {
  const _TarjetaTurno({
    required this.turnoConEstado,
    this.onConsultarFunda,
  });

  final TurnoConEstado turnoConEstado;
  final void Function(String? claveColorFunda, String nombreFunda)?
      onConsultarFunda;

  @override
  Widget build(BuildContext context) {
    final TurnoRecoleccion turno = turnoConEstado.turno;
    final String dia = nombreDiaSemana(turno.diaSemana);
    final String horarioTexto = turno.tieneVentanaHoraria
        ? TextosEs.horarioEstimadoRango(
            turno.horaInicioEstimada!.formatear(),
            turno.horaFinEstimada!.formatear(),
          )
        : TextosEs.horarioEstimadoNoDisponible;

    return Semantics(
      container: true,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    dia,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  if (turnoConEstado.concluidoHoy)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ColoresEstado.grisCacheFondo,
                        border: Border.all(color: ColoresEstado.grisCacheBorde),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.history_toggle_off,
                            size: 16,
                            color: ColoresEstado.grisCacheTexto,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              TextosEs.ventanaConcluidaHoy,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: ColoresEstado.grisCacheTexto,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (turnoConEstado.esHoy)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ColoresEstado.verdeConfirmadoFondo,
                        border: Border.all(
                          color: ColoresEstado.verdeConfirmadoBorde,
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(
                            Icons.today,
                            size: 16,
                            color: ColoresEstado.verdeConfirmadoTexto,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            TextosEs.hoy,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: ColoresEstado.verdeConfirmadoTexto,
                                      fontWeight: FontWeight.w700,
                                    ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              BadgeFunda(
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
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(Icons.schedule, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      horarioTexto,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              if (turno.nota != null &&
                  turno.nota!.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  turno.nota!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
