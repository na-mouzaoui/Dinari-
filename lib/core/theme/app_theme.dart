import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    const indigo = Color(0xFF2563EB);
    final base = ColorScheme.fromSeed(
      seedColor: indigo,
      brightness: brightness,
    );
    // Palette "Indigo Finance" : bleu indigo dominant, teal pour les états
    // neutres (transferts), encre bleu nuit pour le papier.
    final scheme = isDark
        ? base.copyWith(
            // Noir AMOLED + accents vifs
            primary: const Color(0xFF6E9BFF),
            onPrimary: const Color(0xFF001A4D),
            primaryContainer: const Color(0xFF24418F),
            onPrimaryContainer: const Color(0xFFDCE1FF),
            secondary: const Color(0xFFC6D0E6),
            onSecondary: const Color(0xFF283141),
            secondaryContainer: const Color(0xFF3B465A),
            onSecondaryContainer: const Color(0xFFDAE3F5),
            tertiary: const Color(0xFF4ADE80),
            onTertiary: const Color(0xFF00391C),
            tertiaryContainer: const Color(0xFF0B5130),
            onTertiaryContainer: const Color(0xFFA7F3C4),
            error: const Color(0xFFFF6F66),
            onError: const Color(0xFF690005),
            errorContainer: const Color(0xFF93000A),
            onErrorContainer: const Color(0xFFFFDAD6),
            surface: const Color(0xFF000000),
            onSurface: const Color(0xFFF5F8FD),
            onSurfaceVariant: const Color(0xFFB9C6DE),
            surfaceContainerLowest: const Color(0xFF000000),
            surfaceContainerLow: const Color(0xFF0A0E16),
            surfaceContainer: const Color(0xFF0F1520),
            surfaceContainerHigh: const Color(0xFF141B28),
            surfaceContainerHighest: const Color(0xFF1A2230),
            outline: const Color(0xFF7E8CA6),
            outlineVariant: const Color(0xFF262F40),
            inverseSurface: const Color(0xFFE6EAF3),
            onInverseSurface: const Color(0xFF101828),
            inversePrimary: indigo,
            surfaceTint: const Color(0xFF6E9BFF),
          )
        : base.copyWith(
            primary: const Color(0xFF1F4FD8),
            onPrimary: const Color(0xFFFFFFFF),
            primaryContainer: const Color(0xFFDCE1FF),
            onPrimaryContainer: const Color(0xFF001A4D),
            secondary: const Color(0xFF44567A),
            onSecondary: const Color(0xFFFFFFFF),
            secondaryContainer: const Color(0xFFDDE3F0),
            onSecondaryContainer: const Color(0xFF121C2B),
            tertiary: const Color(0xFF15803D),
            onTertiary: const Color(0xFFFFFFFF),
            tertiaryContainer: const Color(0xFFB9F5CE),
            onTertiaryContainer: const Color(0xFF00391C),
            error: const Color(0xFFC81E1E),
            onError: const Color(0xFFFFFFFF),
            errorContainer: const Color(0xFFFFDAD6),
            onErrorContainer: const Color(0xFF410002),
            surface: const Color(0xFFF5F7FB),
            onSurface: const Color(0xFF0F1729),
            onSurfaceVariant: const Color(0xFF3E4B63),
            surfaceContainerLowest: const Color(0xFFFFFFFF),
            surfaceContainerLow: const Color(0xFFFFFFFF),
            surfaceContainer: const Color(0xFFF0F3FA),
            surfaceContainerHigh: const Color(0xFFE7ECF7),
            surfaceContainerHighest: const Color(0xFFDEE4F1),
            outline: const Color(0xFF737F96),
            outlineVariant: const Color(0xFFD3DAE8),
            inverseSurface: const Color(0xFF2A3140),
            onInverseSurface: const Color(0xFFF0F3FA),
            inversePrimary: const Color(0xFFAEC6FF),
            surfaceTint: indigo,
          );

    OutlineInputBorder inputBorder({Color? color}) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: color == null
              ? BorderSide.none
              : BorderSide(color: color, width: 1),
        );

    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: scheme.surface,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: (isDark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark)
            .copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: scheme.surface,
          systemNavigationBarIconBrightness:
              isDark ? Brightness.light : Brightness.dark,
        ),
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          color: scheme.onSurface,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: scheme.primary.withValues(alpha: isDark ? 0.18 : 0.14),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11.5,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: isDark ? 0.7 : 0.9),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        border: inputBorder(),
        enabledBorder: inputBorder(color: scheme.outlineVariant),
        focusedBorder: inputBorder(color: scheme.primary),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: BorderSide(color: scheme.outlineVariant),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 2,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
