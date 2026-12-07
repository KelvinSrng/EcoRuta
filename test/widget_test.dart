import 'package:ecoruta_loja/app.dart';
import 'package:ecoruta_loja/core/textos/textos_es.dart';
import 'package:ecoruta_loja/features/barrios/application/providers.dart';
import 'package:ecoruta_loja/features/barrios/domain/barrio_consultado.dart';
import 'package:ecoruta_loja/features/barrios/domain/catalogo_barrios_repository.dart';
import 'package:ecoruta_loja/features/barrios/domain/estado_consulta_barrio.dart';
import 'package:ecoruta_loja/features/barrios/domain/origen_dato.dart';
import 'package:ecoruta_loja/features/horarios/application/providers.dart';
import 'package:ecoruta_loja/features/horarios/domain/estado_horario_barrio.dart';
import 'package:ecoruta_loja/features/horarios/domain/horario_barrios_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fixtures/barrios_fixture.dart';

class _SmokeRepo implements CatalogoBarriosRepository {
  @override
  Future<EstadoConsultaBarrio> consultarCatalogo() async {
    return ConsultaDisponible(
      barrios: <BarrioConsultado>[
        BarriosFixture.consultar(BarriosFixture.sanSebastian),
      ],
      origen: OrigenDato.servidor,
    );
  }
}

class _SmokeHorarioRepo implements HorarioBarriosRepository {
  @override
  Future<EstadoHorarioBarrio> consultarPorBarrio(String barrioId) async =>
      HorarioSinPublicar(barrioId: barrioId);
}

void main() {
  testWidgets('EcoRutaApp arranca en pantalla de selección sin cuenta ni GPS',
      (WidgetTester tester) async {
    await initializeDateFormatting('es_EC');
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sharedPreferencesProvider.overrideWithValue(prefs),
          catalogoBarriosRepositoryProvider.overrideWithValue(_SmokeRepo()),
          horarioBarriosRepositoryProvider.overrideWithValue(
            _SmokeHorarioRepo(),
          ),
        ],
        child: const EcoRutaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(TextosEs.seleccionTitulo), findsOneWidget);
    expect(find.text('San Sebastián'), findsOneWidget);
  });
}
