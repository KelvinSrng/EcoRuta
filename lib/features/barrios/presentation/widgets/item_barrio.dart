import 'package:flutter/material.dart';

import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';
import '../../domain/barrio.dart';
import '../../domain/barrio_consultado.dart';
import 'indicador_estado_dato.dart';

class ItemBarrio extends StatelessWidget {
  const ItemBarrio({
    super.key,
    required this.item,
    required this.onTap,
  });

  final BarrioConsultado item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Barrio barrio = item.barrio;
    final String estadoTexto = resumenEstadoDatos(
      fiabilidad: item.fiabilidad,
      origen: item.origen,
    );
    final String etiquetaAccesible = TextosEs.itemBarrioSemantics(
      nombreOficial: barrio.nombreOficial,
      parroquia: barrio.parroquia,
      estado: estadoTexto,
    );

    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      label: etiquetaAccesible,
      excludeSemantics: true,
      child: Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          key: Key('item_barrio_${barrio.id}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: TemaApp.alturaTactilMinima,
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          barrio.nombreOficial,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  if (barrio.parroquia != null &&
                      barrio.parroquia!.trim().isNotEmpty) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      TextosEs.parroquiaLabel(barrio.parroquia!),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                  const SizedBox(height: 10),
                  IndicadorEstadoDato(
                    fiabilidad: item.fiabilidad,
                    origen: item.origen,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
