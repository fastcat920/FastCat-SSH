import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'code_theme.dart';

bool get desktopUI =>
    !kIsWeb &&
    {
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    }.contains(defaultTargetPlatform);

ThemeData buildAppTheme(String accent, Brightness brightness) {
  final colors = ColorScheme.fromSeed(
    seedColor: brandColors[accent] ?? brandColors['mint']!,
    brightness: brightness,
  );
  final border = OutlineInputBorder(borderRadius: BorderRadius.circular(10));
  final compact = desktopUI;
  final text = Typography.englishLike2021.apply(
    fontSizeFactor: compact ? .9 : 1,
    bodyColor: colors.onSurface,
    displayColor: colors.onSurface,
  );
  return ThemeData(
    textTheme: text,
    visualDensity: compact ? VisualDensity.compact : VisualDensity.standard,
    materialTapTargetSize: compact
        ? MaterialTapTargetSize.shrinkWrap
        : MaterialTapTargetSize.padded,
    listTileTheme: compact
        ? const ListTileThemeData(
            dense: true,
            minVerticalPadding: 4,
            horizontalTitleGap: 10,
            contentPadding: EdgeInsets.symmetric(horizontal: 12),
          )
        : const ListTileThemeData(),
    iconButtonTheme: IconButtonThemeData(
      style: compact
          ? IconButton.styleFrom(
              iconSize: 18,
              minimumSize: const Size(30, 30),
              padding: const EdgeInsets.all(5),
            )
          : null,
    ),
    textButtonTheme: TextButtonThemeData(
      style: compact
          ? TextButton.styleFrom(
              minimumSize: const Size(30, 30),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            )
          : null,
    ),
    colorScheme: colors,
    useMaterial3: true,
    scaffoldBackgroundColor: colors.surface,
    canvasColor: colors.surface,
    extensions: [
      CodePalette.named('classic', brightness == Brightness.dark).copyWith(
        background: colors.surfaceContainerLow,
        foreground: colors.onSurface,
      ),
    ],
    dialogTheme: DialogThemeData(backgroundColor: colors.surfaceContainerHigh),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLow,
      border: border,
      enabledBorder: border.copyWith(
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
      contentPadding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 14,
        vertical: compact ? 10 : 14,
      ),
      isDense: true,
      floatingLabelBehavior: FloatingLabelBehavior.always,
    ),
  );
}
