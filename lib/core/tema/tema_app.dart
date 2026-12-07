import 'package:flutter/material.dart';

abstract final class ColoresEstado {
  static const Color verdeConfirmadoTexto = Color(0xFF14532D);
  static const Color verdeConfirmadoFondo = Color(0xFFDCFCE7);
  static const Color verdeConfirmadoBorde = Color(0xFF86EFAC);

  static const Color grisCacheTexto = Color(0xFF1E3A5F);
  static const Color grisCacheFondo = Color(0xFFE2E8F0);
  static const Color grisCacheBorde = Color(0xFF94A3B8);

  static const Color ambarAvisoTexto = Color(0xFF78350F);
  static const Color ambarAvisoFondo = Color(0xFFFEF3C7);
  static const Color ambarAvisoBorde = Color(0xFFF59E0B);

  static const Color ambarOscuroTexto = Color(0xFF7C2D12);
  static const Color ambarOscuroFondo = Color(0xFFFFEDD5);
  static const Color ambarOscuroBorde = Color(0xFFEA580C);

  static const Color rojoErrorTexto = Color(0xFF7F1D1D);
  static const Color rojoErrorFondo = Color(0xFFFEE2E2);
  static const Color rojoErrorBorde = Color(0xFFEF4444);
}

abstract final class ColoresMarca {
  static const Color verdeBosque = Color(0xFF1B5E20);
  static const Color verdeBosqueOscuro = Color(0xFF14532D);
  static const Color verdeEsmeralda = Color(0xFF0F766E);
  static const Color verdeSuaveFondo = Color(0xFFECFDF5);
  static const Color verdeSuaveBorde = Color(0xFFA7F3D0);
  static const Color fondoLienzo = Color(0xFFF4F7F5);
  static const Color bordeTarjeta = Color(0xFFE2E8F0);
  static const Color textoSecundario = Color(0xFF475569);
}

abstract final class TemaApp {
  static const double alturaTactilMinima = 48.0;
  static const double anchoMaximoContenido = 920.0;
  static const double puntoQuiebreEscritorio = 720.0;

  static ThemeData construir() {
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: ColoresMarca.verdeBosque,
      secondary: ColoresMarca.verdeEsmeralda,
      brightness: Brightness.light,
      surface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: ColoresMarca.fondoLienzo,
      appBarTheme: const AppBarTheme(
        backgroundColor: ColoresMarca.verdeBosque,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: ColoresMarca.bordeTarjeta),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: ColoresEstado.verdeConfirmadoFondo,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
          (Set<WidgetState> states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? ColoresMarca.verdeBosqueOscuro
                : ColoresMarca.textoSecundario,
          ),
        ),
      ),
      navigationRailTheme: const NavigationRailThemeData(
        backgroundColor: Colors.white,
        indicatorColor: ColoresEstado.verdeConfirmadoFondo,
        selectedIconTheme: IconThemeData(color: ColoresMarca.verdeBosqueOscuro),
        unselectedIconTheme: IconThemeData(color: ColoresMarca.textoSecundario),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(alturaTactilMinima, alturaTactilMinima),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(alturaTactilMinima, alturaTactilMinima),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          side: const BorderSide(color: ColoresMarca.bordeTarjeta, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(alturaTactilMinima, alturaTactilMinima),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(alturaTactilMinima, alturaTactilMinima),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ColoresMarca.bordeTarjeta),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: ColoresMarca.bordeTarjeta),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: ColoresMarca.verdeBosque,
            width: 1.8,
          ),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
