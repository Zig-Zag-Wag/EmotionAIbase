import 'package:flutter/material.dart';

/// Semantic tokens not covered by Material 3 (UIUX §1.3).
final class FoundationSemanticColors
    extends ThemeExtension<FoundationSemanticColors> {
  const FoundationSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color onInfoContainer;

  static const FoundationSemanticColors light = FoundationSemanticColors(
    success: Color(0xFF1B7A4B),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFD7F5E4),
    onSuccessContainer: Color(0xFF0E4B2C),
    warning: Color(0xFF9A6700),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFFE7B3),
    onWarningContainer: Color(0xFF6B4700),
    info: Color(0xFF2E5FA8),
    onInfo: Color(0xFFFFFFFF),
    infoContainer: Color(0xFFDBE9FF),
    onInfoContainer: Color(0xFF1B3F75),
  );

  static const FoundationSemanticColors dark = FoundationSemanticColors(
    success: Color(0xFF7BD6A0),
    onSuccess: Color(0xFF0C3B26),
    successContainer: Color(0xFF1B4C33),
    onSuccessContainer: Color(0xFFD7F5E4),
    warning: Color(0xFFF0C674),
    onWarning: Color(0xFF4A3400),
    warningContainer: Color(0xFF5C4200),
    onWarningContainer: Color(0xFFFFE7B3),
    info: Color(0xFF9CC0FF),
    onInfo: Color(0xFF16325E),
    infoContainer: Color(0xFF25406E),
    onInfoContainer: Color(0xFFDBE9FF),
  );

  @override
  FoundationSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? onInfoContainer,
  }) {
    return FoundationSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
    );
  }

  @override
  FoundationSemanticColors lerp(
    ThemeExtension<FoundationSemanticColors>? other,
    double t,
  ) {
    if (other is! FoundationSemanticColors) {
      return this;
    }
    return FoundationSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
    );
  }
}

/// Single place to swap font family for derived apps (UIUX §2.2).
final class FoundationTypography extends ThemeExtension<FoundationTypography> {
  const FoundationTypography({this.fontFamily});

  final String? fontFamily;

  @override
  FoundationTypography copyWith({Object? fontFamily = _unset}) {
    return FoundationTypography(
      fontFamily: identical(fontFamily, _unset)
          ? this.fontFamily
          : fontFamily as String?,
    );
  }

  @override
  FoundationTypography lerp(ThemeExtension<FoundationTypography>? other, double t) =>
      other is FoundationTypography ? other : this;

  static const Object _unset = Object();
}

/// 4dp-based spacing, radii and touch targets (UIUX §3).
final class FoundationSpacing extends ThemeExtension<FoundationSpacing> {
  const FoundationSpacing({
    this.spaceXs = 4,
    this.spaceSm = 8,
    this.spaceMd = 12,
    this.spaceLg = 16,
    this.spaceXl = 24,
    this.spaceXxl = 32,
    this.spaceHuge = 48,
    this.spaceGiant = 64,
    this.radiusSm = 4,
    this.radiusMd = 8,
    this.radiusLg = 12,
    this.radiusXl = 16,
    this.radiusPill = 28,
    this.minTouchTarget = 44,
    this.buttonHeight = 48,
    this.iconButtonSize = 48,
    this.listRowHeight = 56,
    this.micButtonSize = 72,
  });

  final double spaceXs;
  final double spaceSm;
  final double spaceMd;
  final double spaceLg;
  final double spaceXl;
  final double spaceXxl;
  final double spaceHuge;
  final double spaceGiant;
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusXl;
  final double radiusPill;
  final double minTouchTarget;
  final double buttonHeight;
  final double iconButtonSize;
  final double listRowHeight;
  final double micButtonSize;

  @override
  FoundationSpacing copyWith() => this;

  @override
  FoundationSpacing lerp(ThemeExtension<FoundationSpacing>? other, double t) =>
      other is FoundationSpacing ? other : this;
}

/// Light / dark ThemeData built only from the frozen UIUX palette.
abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: isLight ? const Color(0xFF5B4BA8) : const Color(0xFFC2B6FF),
      onPrimary: isLight ? const Color(0xFFFFFFFF) : const Color(0xFF2A1C5E),
      primaryContainer:
          isLight ? const Color(0xFFE8E2FA) : const Color(0xFF3E306F),
      onPrimaryContainer:
          isLight ? const Color(0xFF3F2F86) : const Color(0xFFE8E2FA),
      secondary: isLight ? const Color(0xFF2E7D78) : const Color(0xFF8FD8CC),
      onSecondary: isLight ? const Color(0xFFFFFFFF) : const Color(0xFF123B37),
      secondaryContainer:
          isLight ? const Color(0xFFD6EFEA) : const Color(0xFF1D4B46),
      onSecondaryContainer:
          isLight ? const Color(0xFF15544F) : const Color(0xFFD6EFEA),
      tertiary: isLight ? const Color(0xFF9A6700) : const Color(0xFFF0C674),
      onTertiary: isLight ? const Color(0xFFFFFFFF) : const Color(0xFF4A3400),
      tertiaryContainer:
          isLight ? const Color(0xFFFFE7B3) : const Color(0xFF5C4200),
      onTertiaryContainer:
          isLight ? const Color(0xFF6B4700) : const Color(0xFFFFE7B3),
      error: isLight ? const Color(0xFFB3261E) : const Color(0xFFF2B8B5),
      onError: isLight ? const Color(0xFFFFFFFF) : const Color(0xFF601410),
      errorContainer:
          isLight ? const Color(0xFFF9DEDC) : const Color(0xFF8C1D18),
      onErrorContainer:
          isLight ? const Color(0xFF8C1D18) : const Color(0xFFF9DEDC),
      surface: isLight ? const Color(0xFFFFFFFF) : const Color(0xFF1B1A22),
      onSurface: isLight ? const Color(0xFF1B1A22) : const Color(0xFFE8E5F0),
      surfaceContainerLowest:
          isLight ? const Color(0xFFFFFFFF) : const Color(0xFF0C0B10),
      surfaceContainerLow:
          isLight ? const Color(0xFFF5F3FA) : const Color(0xFF16151D),
      surfaceContainer:
          isLight ? const Color(0xFFEFEDF6) : const Color(0xFF1E1D26),
      surfaceContainerHigh:
          isLight ? const Color(0xFFE8E5F0) : const Color(0xFF282730),
      surfaceContainerHighest:
          isLight ? const Color(0xFFE1DEEA) : const Color(0xFF33323B),
      onSurfaceVariant:
          isLight ? const Color(0xFF49475A) : const Color(0xFFCAC7D8),
      outline: isLight ? const Color(0xFF74738A) : const Color(0xFF9694AB),
      outlineVariant:
          isLight ? const Color(0xFFE1DEEA) : const Color(0xFF49475A),
      shadow: const Color(0xFF000000),
      scrim: const Color(0xFF000000),
      inverseSurface:
          isLight ? const Color(0xFF30303B) : const Color(0xFFE8E5F0),
      onInverseSurface:
          isLight ? const Color(0xFFF5F3FA) : const Color(0xFF30303B),
      inversePrimary:
          isLight ? const Color(0xFFC2B6FF) : const Color(0xFF5B4BA8),
      surfaceTint:
          isLight ? const Color(0xFF5B4BA8) : const Color(0xFFC2B6FF),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: _textTheme(),
      extensions: <ThemeExtension<dynamic>>[
        isLight ? FoundationSemanticColors.light : FoundationSemanticColors.dark,
        const FoundationTypography(),
        const FoundationSpacing(),
      ],
    );
  }

  static TextTheme _textTheme() {
    const headline = TextStyle(fontSize: 32, height: 40 / 32, fontWeight: FontWeight.w600);
    const title = TextStyle(fontSize: 22, height: 28 / 22, fontWeight: FontWeight.w600);
    const body = TextStyle(fontSize: 16, height: 24 / 16, letterSpacing: 0.5);
    const label = TextStyle(fontSize: 14, height: 20 / 14, fontWeight: FontWeight.w500);
    return TextTheme(
      displayLarge: headline.copyWith(fontSize: 57, height: 64 / 57),
      displayMedium: headline.copyWith(fontSize: 45, height: 52 / 45),
      displaySmall: headline.copyWith(fontSize: 36, height: 44 / 36),
      headlineLarge: headline,
      headlineMedium: headline.copyWith(fontSize: 28, height: 36 / 28),
      headlineSmall: headline.copyWith(fontSize: 24, height: 32 / 24),
      titleLarge: title,
      titleMedium: title.copyWith(fontSize: 16, height: 24 / 16, letterSpacing: 0.15),
      titleSmall: title.copyWith(fontSize: 14, height: 20 / 14, letterSpacing: 0.1),
      bodyLarge: body,
      bodyMedium: body.copyWith(fontSize: 14, height: 20 / 14, letterSpacing: 0.25),
      bodySmall: body.copyWith(fontSize: 12, height: 16 / 12, letterSpacing: 0.4),
      labelLarge: label,
      labelMedium: label.copyWith(fontSize: 12, height: 16 / 12, letterSpacing: 0.5),
      labelSmall: label.copyWith(fontSize: 11, height: 16 / 11, letterSpacing: 0.5),
    );
  }
}
