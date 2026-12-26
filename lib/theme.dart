import 'package:material_ui/material_ui.dart';

const red = Color(0xffed3039);

ThemeData appTheme(bool dark) {
  final bg = dark ? const Color(0xff170e10) : const Color(0xfffff0f0);
  final surface = dark ? const Color(0xff291c20) : const Color(0xfffffcfc);
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: red,
      brightness: dark ? Brightness.dark : Brightness.light,
      surface: surface,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 22,
        color: dark ? Colors.white : Colors.black,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: bg,
      indicatorColor: red,
      height: 66,
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
      ),
    ),
    dividerColor: dark ? Colors.white12 : Colors.black12,
  );
}
