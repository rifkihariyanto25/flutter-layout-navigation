import 'package:material_ui/material_ui.dart';

/// Warna lembar jawaban komputer: formulir dicetak dengan tinta merah muda,
/// isian memakai pensil (onSurface).
ThemeData appTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors =
      ColorScheme.fromSeed(
        seedColor: const Color(0xFFC2185B),
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xFFFF9DBF) : const Color(0xFFB3124F),
        onPrimary: dark ? const Color(0xFF4A0622) : Colors.white,
        surface: dark ? const Color(0xFF17141A) : const Color(0xFFFBEFF4),
        // Kertas lembar jawaban
        surfaceContainerLowest: dark ? const Color(0xFF242028) : Colors.white,
        onSurface: dark ? const Color(0xFFF5EEF2) : const Color(0xFF22242B),
        onSurfaceVariant: dark
            ? const Color(0xFFC9BCC4)
            : const Color(0xFF5F5560),
        outline: dark ? const Color(0xFFC06A8D) : const Color(0xFFCB5F88),
        outlineVariant: dark
            ? const Color(0xFF4A3742)
            : const Color(0xFFF3CEDC),
      );
  final base = ThemeData(colorScheme: colors, fontFamily: 'Archivo');
  final text = base.textTheme;
  const semiBold = TextStyle(fontWeight: FontWeight.w600);
  return base.copyWith(
    textTheme: text.copyWith(
      titleLarge: text.titleLarge!.merge(semiBold),
      titleMedium: text.titleMedium!.merge(semiBold),
    ),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      backgroundColor: colors.surface,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontFamily: 'Archivo',
        fontSize: 26,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surfaceContainerLowest,
      indicatorColor: colors.outlineVariant,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide(color: colors.outline),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLowest,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(color: colors.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(color: colors.outline),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

/// Angka skor yang besar, lebar tiap digit sama.
const scoreStyle = TextStyle(
  fontFamily: 'ArchivoExpanded',
  fontWeight: FontWeight.w700,
  fontFeatures: [FontFeature.tabularFigures()],
);
