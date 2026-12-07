import 'package:flutter/material.dart';

import '../../../../core/fecha/formato_fecha.dart';
import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';
import '../../../barrios/presentation/widgets/indicador_estado_dato.dart';
import '../../domain/guia_consultada.dart';
import '../../domain/residuo_clasificado.dart';

class TarjetaManejoEspecial extends StatelessWidget {
  const TarjetaManejoEspecial({
    super.key,
    required this.seccion,
  });

  final CategoriaEspecialConsultada seccion;

  @override
  Widget build(BuildContext context) {
    final String? fuente = seccion.fuente?.trim();
    final DateTime? actualizadoEl = seccion.actualizadoEl;

    return Semantics(
      container: true,
      child: Container(
        key: const Key('tarjeta_manejo_especial'),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ColoresEstado.ambarOscuroFondo,
          border: Border.all(color: ColoresEstado.ambarOscuroBorde),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.warning_amber_rounded,
                  color: ColoresEstado.ambarOscuroTexto,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    seccion.titulo,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: ColoresEstado.ambarOscuroTexto,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            IndicadorEstadoDato(
              fiabilidad: seccion.fiabilidad,
              origen: seccion.origen,
            ),
            const SizedBox(height: 10),
            if (!seccion.puedeMostrarInstrucciones)
              Text(
                TextosEs.categoriaNoConfirmadaAviso,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: ColoresEstado.ambarOscuroTexto,
                      fontWeight: FontWeight.w500,
                    ),
              )
            else ...<Widget>[
              if (seccion.resumen != null &&
                  seccion.resumen!.trim().isNotEmpty) ...<Widget>[
                Text(
                  seccion.resumen!.trim(),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: ColoresEstado.ambarOscuroTexto,
                      ),
                ),
                const SizedBox(height: 8),
              ],
              for (final String ejemplo in seccion.ejemplos)
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 4),
                  child: Text(
                    '• $ejemplo',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: ColoresEstado.ambarOscuroTexto,
                        ),
                  ),
                ),
              if (seccion.ejemplos.isEmpty)
                for (final ResiduoConsultado item in seccion.items)
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 4),
                    child: Text(
                      '• ${item.residuo.nombre}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: ColoresEstado.ambarOscuroTexto,
                          ),
                    ),
                  ),
              if (seccion.indicaciones != null &&
                  seccion.indicaciones!.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  '${TextosEs.indicacionesOficialesTitulo}: ${seccion.indicaciones!.trim()}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: ColoresEstado.ambarOscuroTexto,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ],
            if (fuente != null && fuente.isNotEmpty) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                TextosEs.fuenteLabel(fuente),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: ColoresEstado.ambarOscuroTexto,
                    ),
              ),
            ],
            if (actualizadoEl != null) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                TextosEs.actualizadoLabel(formatearFechaEs(actualizadoEl)),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: ColoresEstado.ambarOscuroTexto,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
