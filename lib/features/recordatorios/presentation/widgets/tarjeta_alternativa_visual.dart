import 'package:flutter/material.dart';

import '../../../../core/fecha/formato_fecha.dart';
import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';
import '../../../horarios/presentation/widgets/badge_funda.dart';
import '../../domain/turno_programable.dart';
import 'tarjeta_proximo_aviso.dart';

class TarjetaAlternativaVisual extends StatelessWidget {
  const TarjetaAlternativaVisual({
    super.key,
    required this.proximoTurno,
  });

  final TurnoProgramable proximoTurno;

  @override
  Widget build(BuildContext context) {
    final ThemeData tema = Theme.of(context);
    final String textoHora = formatearDiaYHoraAviso(proximoTurno);
    final String diaRecoleccion =
        nombreDiaSemana(proximoTurno.diaSemanaRecoleccion);

    return Semantics(
      container: true,
      child: Card(
        key: const Key('tarjeta_alternativa_visual'),
        margin: EdgeInsets.zero,
        color: ColoresEstado.grisCacheFondo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: ColoresEstado.grisCacheBorde),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Icon(
                    Icons.visibility_outlined,
                    color: ColoresEstado.grisCacheTexto,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      TextosEs.alternativaVisualTitulo,
                      style: tema.textTheme.titleMedium?.copyWith(
                        color: ColoresEstado.grisCacheTexto,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                TextosEs.alternativaVisualSubtitulo,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: ColoresEstado.grisCacheTexto,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                TextosEs.horaPreparacionVisualLabel(textoHora),
                style: tema.textTheme.titleSmall?.copyWith(
                  color: ColoresEstado.grisCacheTexto,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              BadgeFunda(
                nombreFunda: proximoTurno.nombreFunda,
                claveColorFunda: proximoTurno.claveColorFunda,
              ),
              const SizedBox(height: 8),
              Text(
                'Recolección ($diaRecoleccion): ${TextosEs.horarioEstimadoRango(proximoTurno.horaInicioEstimada.formatear(), proximoTurno.horaFinEstimada.formatear())}',
                style: tema.textTheme.bodySmall?.copyWith(
                  color: ColoresEstado.grisCacheTexto,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                TextosEs.notaEstimacionReferencial,
                style: tema.textTheme.bodySmall?.copyWith(
                  color: ColoresEstado.grisCacheTexto,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
