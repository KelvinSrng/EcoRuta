import 'package:ecoruta_loja/features/barrios/domain/barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/fiabilidad.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/fiabilidad_guia.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/guia_consultada.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/guia_funda.dart';
import 'package:ecoruta_loja/features/guia_residuos/domain/residuo_clasificado.dart';

abstract final class GuiaResiduosFixture {
  /// Viernes 20 de noviembre de 2026, 07:00 Loja = 12:00 UTC.
  static final DateTime fechaReferenciaUtc = DateTime.utc(2026, 11, 20, 12);

  static const String fuenteEjemplo =
      'Dato de ejemplo - Municipio de Loja (pruebas)';

  static final GuiaFunda verde = GuiaFunda(
    id: 'verde',
    nombreFunda: 'Funda verde (orgánicos)',
    claveColorFunda: 'verde',
    orden: 1,
    resumen: 'Residuos biodegradables de cocina.',
    residuosIncluidos: const <String>[
      'Cáscaras de frutas y verduras',
      'Restos de café y comida',
    ],
    residuosExcluidos: const <String>[
      'Botellas plásticas y envases',
      'Papel higiénico y pañales',
    ],
    indicaciones: 'Escurrir líquidos antes de cerrar la funda.',
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 15, 12),
    activo: true,
  );

  static final GuiaFunda azul = GuiaFunda(
    id: 'azul',
    nombreFunda: 'Funda azul (reciclables)',
    claveColorFunda: 'azul',
    orden: 2,
    resumen: 'Envases y materiales limpios reciclables.',
    residuosIncluidos: const <String>[
      'Botellas plásticas limpias y aplastadas',
      'Cartón y papel seco sin grasa',
    ],
    residuosExcluidos: const <String>[
      'Cartón con grasa o restos de comida',
      'Papel higiénico usado',
    ],
    indicaciones: 'Enjuagar y secar los envases antes de depositarlos.',
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 15, 12),
    activo: true,
  );

  static final GuiaFunda negra = GuiaFunda(
    id: 'negra',
    nombreFunda: 'Funda negra (no aprovechables)',
    claveColorFunda: 'negra',
    orden: 3,
    resumen: 'Desechos comunes no aprovechables.',
    residuosIncluidos: const <String>[
      'Papel higiénico y pañales desechables',
      'Cartón o servilletas con grasa',
    ],
    residuosExcluidos: const <String>[
      'Pilas y baterías usadas',
      'Botellas plásticas limpias',
    ],
    indicaciones: 'Cerrar con doble nudo.',
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 15, 12),
    activo: true,
  );

  static final GuiaFunda especial = GuiaFunda(
    id: 'manejo-especial',
    nombreFunda: 'Manejo especial (no en fundas domiciliarias)',
    claveColorFunda: 'especial',
    esManejoEspecial: true,
    orden: 4,
    resumen: 'No depositar en fundas domiciliarias.',
    residuosIncluidos: const <String>[
      'Pilas y baterías usadas',
      'Aceite de cocina usado en botella cerrada',
    ],
    indicaciones: 'Entregar en puntos autorizados municipales.',
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 15, 12),
    activo: true,
  );

  static final GuiaFunda blancaNoConfirmada = GuiaFunda(
    id: 'blanca-piloto',
    nombreFunda: 'Funda blanca (piloto)',
    claveColorFunda: 'blanca',
    orden: 5,
    resumen: 'Resumen preliminar que no debe mostrarse.',
    residuosIncluidos: const <String>['Ítem preliminar oculto'],
    residuosExcluidos: const <String>['Exclusión preliminar oculta'],
    indicaciones: 'Indicación preliminar oculta.',
    estadoConfirmacion: EstadoConfirmacion.noConfirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 18, 12),
    activo: true,
  );

  static final GuiaFunda grisVencida = GuiaFunda(
    id: 'gris-vencida',
    nombreFunda: 'Funda gris (histórica)',
    claveColorFunda: 'gris',
    orden: 6,
    resumen: 'Categoría con más de 90 días.',
    residuosIncluidos: const <String>['Envases secos clasificados'],
    residuosExcluidos: const <String>['Residuos orgánicos'],
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 6, 1, 12),
    activo: true,
  );

  static final ResiduoClasificado cascaras = ResiduoClasificado(
    id: 'cascaras-fruta',
    nombre: 'Cáscaras de frutas y verduras',
    palabrasClave: const <String>['cascaras', 'fruta', 'organico'],
    disposicion: DisposicionResiduo.enFunda,
    guiaFundaId: 'verde',
    nombreFunda: 'Funda verde (orgánicos)',
    claveColorFunda: 'verde',
    nota: 'Escurrir líquidos antes de cerrar.',
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 15, 12),
    activo: true,
  );

  static final ResiduoClasificado botellaPlastica = ResiduoClasificado(
    id: 'botella-plastica',
    nombre: 'Botella plástica (PET)',
    palabrasClave: const <String>['botella', 'plastica', 'plastico', 'envase'],
    disposicion: DisposicionResiduo.enFunda,
    guiaFundaId: 'azul',
    nombreFunda: 'Funda azul (reciclables)',
    claveColorFunda: 'azul',
    nota: 'Vaciar, aplastar y mantener limpia y seca.',
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 15, 12),
    activo: true,
  );

  static final ResiduoClasificado cartonLimpio = ResiduoClasificado(
    id: 'carton-limpio',
    nombre: 'Cartón y papel limpio',
    palabrasClave: const <String>['carton', 'papel', 'caja'],
    disposicion: DisposicionResiduo.enFunda,
    guiaFundaId: 'azul',
    nombreFunda: 'Funda azul (reciclables)',
    claveColorFunda: 'azul',
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 15, 12),
    activo: true,
  );

  static final ResiduoClasificado cartonConGrasa = ResiduoClasificado(
    id: 'carton-con-grasa',
    nombre: 'Cartón con grasa o restos de comida',
    palabrasClave: const <String>['carton', 'grasa', 'pizza', 'papel sucio'],
    disposicion: DisposicionResiduo.enFunda,
    guiaFundaId: 'negra',
    nombreFunda: 'Funda negra (no aprovechables)',
    claveColorFunda: 'negra',
    nota: 'No va en reciclaje si está manchado con comida.',
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 15, 12),
    activo: true,
  );

  static final ResiduoClasificado pilas = ResiduoClasificado(
    id: 'pilas-usadas',
    nombre: 'Pilas y baterías usadas',
    palabrasClave: const <String>['pilas', 'baterias', 'control remoto'],
    disposicion: DisposicionResiduo.manejoEspecial,
    nota: 'Entregar en puntos autorizados; nunca en funda común.',
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 15, 12),
    activo: true,
  );

  static final ResiduoClasificado capsulasNoConfirmado = ResiduoClasificado(
    id: 'capsulas-cafe',
    nombre: 'Cápsulas mixtas de café',
    palabrasClave: const <String>['capsulas', 'cafe'],
    disposicion: DisposicionResiduo.sinClasificacionConfirmada,
    nombreFunda: 'Funda preliminar que no debe mostrarse',
    claveColorFunda: 'negra',
    nota: 'Nota preliminar que no debe mostrarse.',
    estadoConfirmacion: EstadoConfirmacion.noConfirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 11, 18, 12),
    activo: true,
  );

  static final ResiduoClasificado vidrioVencido = ResiduoClasificado(
    id: 'vidrio-vencido',
    nombre: 'Frascos de vidrio',
    palabrasClave: const <String>['vidrio', 'frasco'],
    disposicion: DisposicionResiduo.enFunda,
    guiaFundaId: 'azul',
    nombreFunda: 'Funda azul (reciclables)',
    claveColorFunda: 'azul',
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    fuente: fuenteEjemplo,
    actualizadoEl: DateTime.utc(2026, 6, 1, 12),
    activo: true,
  );

  static const ResiduoClasificado envaseIncompleto = ResiduoClasificado(
    id: 'envase-incompleto',
    nombre: 'Envase multicapa',
    palabrasClave: <String>['tetrapak', 'multicapa'],
    disposicion: DisposicionResiduo.enFunda,
    estadoConfirmacion: EstadoConfirmacion.confirmado,
    activo: true,
  );

  static CategoriaGuiaConsultada consultarCategoria(
    GuiaFunda cat, {
    OrigenDato origen = OrigenDato.servidor,
    DateTime? ahoraUtc,
  }) {
    final DateTime ahora = ahoraUtc ?? fechaReferenciaUtc;
    return CategoriaGuiaConsultada(
      categoria: cat,
      origen: origen,
      fiabilidad: evaluarFiabilidadCategoria(cat, ahora),
    );
  }

  static ResiduoConsultado consultarResiduo(
    ResiduoClasificado res, {
    OrigenDato origen = OrigenDato.servidor,
    DateTime? ahoraUtc,
    GuiaFunda? categoriaVinculada,
  }) {
    final DateTime ahora = ahoraUtc ?? fechaReferenciaUtc;
    final String? fundaEfectiva =
        (categoriaVinculada?.nombreFunda.trim().isNotEmpty ?? false)
            ? categoriaVinculada!.nombreFunda.trim()
            : res.nombreFunda?.trim();
    final String? claveEfectiva =
        (categoriaVinculada?.claveColorFunda?.trim().isNotEmpty ?? false)
            ? categoriaVinculada!.claveColorFunda!.trim()
            : res.claveColorFunda?.trim();
    return ResiduoConsultado(
      residuo: res,
      origen: origen,
      fiabilidad: evaluarFiabilidadResiduo(
        res,
        ahora,
        categoriaVinculada: categoriaVinculada,
      ),
      nombreFundaEfectiva: fundaEfectiva,
      claveColorFundaEfectiva: claveEfectiva,
    );
  }

  static GuiaConsultada guiaCompleta({
    OrigenDato origen = OrigenDato.servidor,
    bool incluirEspecial = true,
    bool incluirNoConfirmado = true,
    bool incluirVencida = false,
    DateTime? ahoraUtc,
  }) {
    final DateTime ahora = ahoraUtc ?? fechaReferenciaUtc;
    final List<GuiaFunda> bases = <GuiaFunda>[
      verde,
      azul,
      negra,
      if (incluirNoConfirmado) blancaNoConfirmada,
      if (incluirVencida) grisVencida,
    ];
    final List<CategoriaGuiaConsultada> categorias = bases
        .map(
          (GuiaFunda cat) => consultarCategoria(
            cat,
            origen: origen,
            ahoraUtc: ahora,
          ),
        )
        .toList(growable: false);

    final List<CategoriaGuiaConsultada> especiales = incluirEspecial
        ? <CategoriaGuiaConsultada>[
            consultarCategoria(especial, origen: origen, ahoraUtc: ahora),
          ]
        : const <CategoriaGuiaConsultada>[];

    final Map<String, GuiaFunda> porId = <String, GuiaFunda>{
      for (final GuiaFunda cat in bases) cat.id: cat,
      if (incluirEspecial) especial.id: especial,
    };

    final List<ResiduoClasificado> itemsBase = <ResiduoClasificado>[
      cascaras,
      botellaPlastica,
      cartonLimpio,
      cartonConGrasa,
      if (incluirEspecial) pilas,
      if (incluirNoConfirmado) capsulasNoConfirmado,
      if (incluirVencida) vidrioVencido,
    ];
    final List<ResiduoConsultado> residuos = itemsBase
        .map(
          (ResiduoClasificado r) => consultarResiduo(
            r,
            origen: origen,
            ahoraUtc: ahora,
            categoriaVinculada:
                r.guiaFundaId != null ? porId[r.guiaFundaId!] : null,
          ),
        )
        .toList(growable: false);

    final List<ResiduoConsultado> residuosEspeciales = residuos
        .where(
          (ResiduoConsultado r) =>
              r.residuo.disposicion == DisposicionResiduo.manejoEspecial,
        )
        .toList(growable: false);

    final CategoriaEspecialConsultada? seccionEspecial =
        construirSeccionEspecial(
      categoriasEspeciales: especiales,
      residuosEspeciales: residuosEspeciales,
      origen: origen,
    );

    final List<Fiabilidad> estados = <Fiabilidad>[
      for (final CategoriaGuiaConsultada c in categorias) c.fiabilidad,
      for (final ResiduoConsultado r in residuos) r.fiabilidad,
      if (seccionEspecial != null) seccionEspecial.fiabilidad,
    ];

    return GuiaConsultada(
      categorias: List<CategoriaGuiaConsultada>.unmodifiable(categorias),
      residuos: List<ResiduoConsultado>.unmodifiable(residuos),
      seccionEspecial: seccionEspecial,
      origen: origen,
      fiabilidadGeneral: combinarFiabilidadGuia(estados),
    );
  }
}
