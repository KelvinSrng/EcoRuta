import 'package:flutter/material.dart';

import '../../../../core/fecha/formato_fecha.dart';
import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';
import '../../../barrios/presentation/widgets/indicador_estado_dato.dart';
import '../../../horarios/presentation/widgets/badge_funda.dart';
import '../../domain/residuo_clasificado.dart';

class TarjetaResiduo extends StatelessWidget {
  const TarjetaResiduo({
    super.key,
    required this.residuoConsultado,
  });

  final ResiduoConsultado residuoConsultado;

  @override
  Widget build(BuildContext context) {
    final ResiduoClasificado item = residuoConsultado.residuo;
    final String? fuente = item.fuente?.trim();
    final DateTime? actualizadoEl = item.actualizadoEl;
    final String? nota = item.nota?.trim();

    return Semantics(
      container: true,
      child: Card(
        key: Key('tarjeta_residuo_${item.id}'),
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                item.nombre,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 10),
              if (!residuoConsultado.puedeMostrarInstruccion) ...<Widget>[
                // Regla Q2 + FR-006: ocultar funda asignada y nota si no está confirmado.
                Text(
                  TextosEs.categoriaNoConfirmadaAviso,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: ColoresEstado.ambarAvisoTexto,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ] else if (item.disposicion ==
                  DisposicionResiduo.manejoEspecial) ...<Widget>[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: ColoresEstado.ambarOscuroFondo,
                    border: Border.all(color: ColoresEstado.ambarOscuroBorde),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 18,
                        color: ColoresEstado.ambarOscuroTexto,
                      ),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          TextosEs.manejoEspecialBadge,
                          style: TextStyle(
                            color: ColoresEstado.ambarOscuroTexto,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  TextosEs.manejoEspecialAviso,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: ColoresEstado.ambarOscuroTexto,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ] else ...<Widget>[
                BadgeFunda(
                  nombreFunda: residuoConsultado.nombreFundaEfectiva,
                  claveColorFunda: residuoConsultado.claveColorFundaEfectiva,
                ),
              ],
              if (residuoConsultado.puedeMostrarInstruccion &&
                  nota != null &&
                  nota.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  nota,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 10),
              IndicadorEstadoDato(
                fiabilidad: residuoConsultado.fiabilidad,
                origen: residuoConsultado.origen,
              ),
              if (fuente != null && fuente.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  TextosEs.fuenteLabel(fuente),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (actualizadoEl != null) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  TextosEs.actualizadoLabel(formatearFechaEs(actualizadoEl)),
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
