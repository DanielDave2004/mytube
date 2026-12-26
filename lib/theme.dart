import 'package:material_ui/material_ui.dart';

const red = Color(0xffef3038);
ThemeData appTheme(bool dark) =>
    buildTheme(dark ? Brightness.dark : Brightness.light);

class VideoColors {
  final Color background;
  final Color surface;
  final Color border;
  final Color muted; // video metadata
  final Color text;
  final Color strong; // accent bars, stars, focus borders
  final Color soft; // text buttons, selected drawer item
  final Color selectedTint; // highlight behind the selected drawer item

  const VideoColors({
    required this.background,
    required this.surface,
    required this.border,
    required this.muted,
    required this.text,
    required this.strong,
    required this.soft,
    required this.selectedTint,
  });

  factory VideoColors.from(Brightness brightness) {
    if (brightness == Brightness.dark) {
      return const VideoColors(
        background: Color(0xFF150E10),
        surface: Color(0xFF21171A),
        border: Color(0xFF39282C),
        muted: Color(0xFFC4A0A5),
        text: Color(0xFFF9E4E6),
        strong: Color(0xFFFF969B),
        soft: Color(0xFFFFAEB1),
        selectedTint: Color(0xFF422125),
      );
    }

    return const VideoColors(
      background: Color(0xFFFFF0F1),
      surface: Colors.white,
      border: Color(0xFFEBCED1),
      muted: Color(0xFF79484D),
      text: Color(0xFF2C0E12),
      strong: Color(0xFFC5202A),
      soft: Color(0xFFB41B25),
      selectedTint: Color(0xFFFFDADD),
    );
  }
}

VideoColors _colorsOf(BuildContext context) {
  final theme = Theme.of(context);
  return VideoColors.from(theme.brightness);
}

// Border color that matches the current theme
Color borderColorOf(BuildContext context) => _colorsOf(context).border;

// Softer text color (video metadata)
Color mutedColorOf(BuildContext context) => _colorsOf(context).muted;

// Highlight color behind the selected drawer item
Color selectedTintOf(BuildContext context) => _colorsOf(context).selectedTint;

// Text / icon color of the selected drawer item
Color selectedColorOf(BuildContext context) => _colorsOf(context).soft;

ThemeData buildTheme(Brightness brightness) {
  final bool dark = brightness == Brightness.dark;
  final VideoColors c = VideoColors.from(brightness);

  final ColorScheme scheme =
      ColorScheme.fromSeed(seedColor: red, brightness: brightness).copyWith(
        primary: red,
        onPrimary: Colors.white,
        secondary: c.strong,
        onSecondary: Colors.white,
        secondaryContainer: red,
        onSecondaryContainer: Colors.white,
        tertiary: c.soft,
        surface: c.surface,
        onSurface: c.text,
        onSurfaceVariant: c.muted,
        outlineVariant: c.border,
      );

  OutlineInputBorder fieldBorder(Color color, double width) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.background,
    dividerColor: c.border,
    dividerTheme: DividerThemeData(color: c.border),

    // flat top bar that blends into the page
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      foregroundColor: c.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Roboto',
        color: c.text,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: red,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: c.soft),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: red,
      foregroundColor: Colors.white,
      elevation: 3,
      extendedTextStyle: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 16,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      hintStyle: TextStyle(color: c.muted),
      border: fieldBorder(c.border, 1),
      enabledBorder: fieldBorder(c.border, 1),
      focusedBorder: fieldBorder(c.strong, 2),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: red,
      inactiveTrackColor: c.border,
      thumbColor: red,
      overlayColor: red.withValues(alpha: 0.15),
      trackHeight: 4,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: c.strong,
      selectionHandleColor: c.strong,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: red,
      elevation: 0,
      height: 68,
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      insetPadding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      actionTextColor: dark ? Colors.white : red,
      backgroundColor: dark ? red : c.text,
      contentTextStyle: TextStyle(
        color: dark ? Colors.white : c.background,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}
