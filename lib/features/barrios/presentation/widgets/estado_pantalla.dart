import 'package:flutter/material.dart';

import '../../../../core/tema/tema_app.dart';
import '../../../../core/textos/textos_es.dart';
import '../../domain/estado_consulta_barrio.dart';

class EstadoPantalla extends StatelessWidget {
  const EstadoPantalla({
    super.key,
    required this.icono,
    required this.mensaje,
    required this.colorTexto,
    required this.colorFondo,
    required this.colorBorde,
    this.titulo,
    this.cargando = false,
    this.textoAccionPrimaria,
    this.onAccionPrimaria,
    this.accionPrimariaDeshabilitada = false,
    this.hintAccionDeshabilitada,
    this.textoAccionSecundaria,
    this.onAccionSecundaria,
  });

  factory EstadoPantalla.cargando({Key? key}) {
    return EstadoPantalla(
      key: key ?? const Key('estado_cargando'),
      icono: Icons.hourglass_top,
      mensaje: TextosEs.cargandoBarrios,
      colorTexto: ColoresEstado.grisCacheTexto,
      colorFondo: ColoresEstado.grisCacheFondo,
      colorBorde: ColoresEstado.grisCacheBorde,
      cargando: true,
    );
  }

  factory EstadoPantalla.sinConexionSinDatos({
    Key? key,
    required VoidCallback onReintentar,
  }) {
    return EstadoPantalla(
      key: key ?? const Key('estado_sin_conexion_sin_datos'),
      icono: Icons.wifi_off,
      mensaje: TextosEs.sinConexionSinDatos,
      colorTexto: ColoresEstado.grisCacheTexto,
      colorFondo: ColoresEstado.grisCacheFondo,
      colorBorde: ColoresEstado.grisCacheBorde,
      textoAccionPrimaria: TextosEs.reintentar,
      onAccionPrimaria: onReintentar,
    );
  }

  factory EstadoPantalla.error({
    Key? key,
    required TipoError tipo,
    required VoidCallback onReintentar,
  }) {
    return EstadoPantalla(
      key: key ?? const Key('estado_error'),
      icono: tipo == TipoError.tiempoAgotado
          ? Icons.schedule
          : Icons.error_outline,
      mensaje: tipo == TipoError.tiempoAgotado
          ? TextosEs.errorTiempoAgotado
          : TextosEs.errorServicio,
      colorTexto: ColoresEstado.rojoErrorTexto,
      colorFondo: ColoresEstado.rojoErrorFondo,
      colorBorde: ColoresEstado.rojoErrorBorde,
      textoAccionPrimaria: TextosEs.reintentar,
      onAccionPrimaria: onReintentar,
    );
  }

  factory EstadoPantalla.catalogoVacio({
    Key? key,
    required VoidCallback onReintentar,
  }) {
    return EstadoPantalla(
      key: key ?? const Key('estado_catalogo_vacio'),
      icono: Icons.location_city_outlined,
      mensaje: TextosEs.catalogoVacio,
      colorTexto: ColoresEstado.ambarAvisoTexto,
      colorFondo: ColoresEstado.ambarAvisoFondo,
      colorBorde: ColoresEstado.ambarAvisoBorde,
      textoAccionPrimaria: TextosEs.reintentar,
      onAccionPrimaria: onReintentar,
    );
  }

  factory EstadoPantalla.busquedaSinResultados({
    Key? key,
    required String busqueda,
    required VoidCallback onLimpiar,
  }) {
    return EstadoPantalla(
      key: key ?? const Key('estado_busqueda_sin_resultados'),
      icono: Icons.search_off,
      mensaje: TextosEs.busquedaSinResultados(busqueda),
      colorTexto: ColoresEstado.ambarAvisoTexto,
      colorFondo: ColoresEstado.ambarAvisoFondo,
      colorBorde: ColoresEstado.ambarAvisoBorde,
      textoAccionPrimaria: TextosEs.limpiarBusqueda,
      onAccionPrimaria: onLimpiar,
    );
  }

  factory EstadoPantalla.barrioYaNoVigente({
    Key? key,
    required String nombreRespaldo,
    required VoidCallback onElegirOtro,
  }) {
    return EstadoPantalla(
      key: key ?? const Key('estado_barrio_ya_no_vigente'),
      icono: Icons.warning_amber_rounded,
      titulo: TextosEs.barrioYaNoVigenteTitulo,
      mensaje: TextosEs.barrioYaNoVigenteSubtitulo(nombreRespaldo),
      colorTexto: ColoresEstado.ambarOscuroTexto,
      colorFondo: ColoresEstado.ambarOscuroFondo,
      colorBorde: ColoresEstado.ambarOscuroBorde,
      textoAccionPrimaria: TextosEs.elegirOtroBarrio,
      onAccionPrimaria: onElegirOtro,
    );
  }

  factory EstadoPantalla.barrioNoVerificable({
    Key? key,
    required String nombreRespaldo,
    required VoidCallback onReintentar,
    required VoidCallback onCambiarBarrio,
  }) {
    return EstadoPantalla(
      key: key ?? const Key('estado_barrio_no_verificable'),
      icono: Icons.cloud_off,
      mensaje: TextosEs.barrioNoVerificable(nombreRespaldo),
      colorTexto: ColoresEstado.grisCacheTexto,
      colorFondo: ColoresEstado.grisCacheFondo,
      colorBorde: ColoresEstado.grisCacheBorde,
      textoAccionPrimaria: TextosEs.reintentar,
      onAccionPrimaria: onReintentar,
      textoAccionSecundaria: TextosEs.cambiarBarrio,
      onAccionSecundaria: onCambiarBarrio,
    );
  }

  factory EstadoPantalla.funcionesDeshabilitadasSinBarrio({
    Key? key,
    required VoidCallback onElegirBarrio,
  }) {
    return EstadoPantalla(
      key: key ?? const Key('estado_funciones_sin_barrio'),
      icono: Icons.lock_outline,
      titulo: TextosEs.proximasFuncionesTitulo,
      mensaje: TextosEs.funcionesDependientesSinBarrio,
      colorTexto: ColoresEstado.ambarAvisoTexto,
      colorFondo: ColoresEstado.ambarAvisoFondo,
      colorBorde: ColoresEstado.ambarAvisoBorde,
      textoAccionPrimaria: TextosEs.elegirBarrio,
      onAccionPrimaria: onElegirBarrio,
      textoAccionSecundaria: TextosEs.proximasFuncionesTitulo,
      accionPrimariaDeshabilitada: false,
      hintAccionDeshabilitada: TextosEs.funcionesDependientesHint,
    );
  }

  final IconData icono;
  final String? titulo;
  final String mensaje;
  final Color colorTexto;
  final Color colorFondo;
  final Color colorBorde;
  final bool cargando;
  final String? textoAccionPrimaria;
  final VoidCallback? onAccionPrimaria;
  final bool accionPrimariaDeshabilitada;
  final String? hintAccionDeshabilitada;
  final String? textoAccionSecundaria;
  final VoidCallback? onAccionSecundaria;

  @override
  Widget build(BuildContext context) {
    final String anuncio = titulo != null ? '$titulo. $mensaje' : mensaje;

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorFondo,
          border: Border.all(color: colorBorde),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Semantics(
              label: anuncio,
              excludeSemantics: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (cargando)
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: colorTexto,
                      ),
                    )
                  else
                    Icon(icono, color: colorTexto, size: 26),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (titulo != null) ...<Widget>[
                          Text(
                            titulo!,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: colorTexto,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 4),
                        ],
                        Text(
                          mensaje,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: colorTexto,
                                    fontWeight: FontWeight.w500,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (textoAccionPrimaria != null) ...<Widget>[
              const SizedBox(height: 14),
              FilledButton(
                onPressed:
                    accionPrimariaDeshabilitada ? null : onAccionPrimaria,
                child: Text(textoAccionPrimaria!),
              ),
            ],
            if (textoAccionSecundaria != null) ...<Widget>[
              const SizedBox(height: 8),
              Semantics(
                hint:
                    onAccionSecundaria == null ? hintAccionDeshabilitada : null,
                child: OutlinedButton(
                  onPressed: onAccionSecundaria,
                  child: Text(textoAccionSecundaria!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
