import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// GigGuard colours, from docs/design/README.md and the prototype's CSS.
/// The cream is the one used in the design screens.
class AppColors {
  static const cream = Color(0xFFF7F5EF); // page background
  static const green = Color(0xFF1F5C45); // primary
  static const greenDark = Color(0xFF0F3B2C);
  static const greenLight = Color(0xFF256B51); // start of the gradients
  static const greenMid = Color(0xFF3F8A6C); // third chart colour
  static const greenPale = Color(0xFFA9CBB8); // fourth chart colour
  static const greenSoft = Color(0xFFE7F0EA); // icon backgrounds
  static const amber = Color(0xFFC9882E); // spending
  static const amberText = Color(0xFFA8691A); // darker, so text is readable
  static const amberSoft = Color(0xFFFBF0DC);
  static const amberLine = Color(0xFFF0DCB6);
  static const red = Color(0xFFB3443A); // warnings
  static const redSoft = Color(0xFFF8E6E3);
  static const blue = Color(0xFF4A5A7A); // transport icon
  static const blueSoft = Color(0xFFEEF0F5);
  static const ink = Color(0xFF18231E); // normal text
  static const muted = Color(0xFF6C7470);
  static const faint = Color(0xFF8B928E); // inactive tabs, arrows
  static const line = Color(0xFFE8E4D9); // card borders
  static const divider = Color(0xFFEFECE4); // lines inside cards
  static const track = Color(0xFFEEEBE2); // empty part of a bar
  static const segment = Color(0xFFEBE7DC); // behind the segment control
  static const switchOff = Color(0xFFDCD8CD);
}

/// The green gradient of the hero card, the logo and the + button.
const greenGradient = LinearGradient(
  begin: Alignment(-0.45, -1),
  end: Alignment(0.45, 1),
  colors: [AppColors.greenLight, Color(0xFF174A38), AppColors.greenDark],
  stops: [0, 0.55, 1],
);

const semiBold = FontWeight.w600;

/// Inter: all normal text. Tabular figures keep digits the same width.
TextStyle inter(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = AppColors.ink,
  double? height,
  double? spacing,
}) => GoogleFonts.inter(
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height ?? 1.21, // Inter's normal line height
  letterSpacing: spacing ?? 0,
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// Load the bundled fonts before the first screen is drawn, so the text does
/// not jump. Never downloads fonts: they are in assets/google_fonts/.
Future<void> loadFonts() {
  GoogleFonts.config.allowRuntimeFetching = false;
  return GoogleFonts.pendingFonts([
    inter(14),
    inter(14, weight: FontWeight.w500),
    inter(14, weight: semiBold),
    inter(14, weight: FontWeight.w700),
    lora(28),
  ]);
}

/// Lora: big headings and important numbers.
TextStyle lora(double size, {Color color = AppColors.ink}) => GoogleFonts.lora(
  fontSize: size,
  fontWeight: semiBold,
  color: color,
  height: 1.15,
  letterSpacing: -0.4,
  fontFeatures: const [], // otherwise it inherits Inter's tabular figures
);

ThemeData buildTheme() {
  final colors = ColorScheme.fromSeed(seedColor: AppColors.green).copyWith(
    primary: AppColors.green,
    secondary: AppColors.amber,
    error: AppColors.red,
    surface: Colors.white,
    onSurface: AppColors.ink,
    surfaceContainerHigh: Colors.white, // dialogs
    surfaceContainerLow: AppColors.cream, // bottom sheets
  );

  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: color),
  );
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(14),
  );

  return ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: AppColors.cream,
    visualDensity: VisualDensity.standard, // same sizes on web and phone
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    textTheme: TextTheme(
      headlineLarge: lora(28),
      headlineSmall: lora(22),
      titleLarge: lora(20),
      titleMedium: inter(15, weight: semiBold),
      titleSmall: inter(14, weight: semiBold),
      bodyLarge: inter(14.5),
      bodyMedium: inter(14),
      bodySmall: inter(12, color: AppColors.muted),
      labelLarge: inter(14, weight: semiBold),
      labelMedium: inter(12),
      labelSmall: inter(11),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      hoverColor: Colors.transparent,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border(AppColors.line),
      enabledBorder: border(AppColors.line),
      focusedBorder: border(AppColors.green),
      errorBorder: border(AppColors.red),
      errorStyle: inter(12, color: AppColors.red),
      hintStyle: inter(14.5, color: AppColors.faint),
      errorMaxLines: 2,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        minimumSize: const Size(64, 47),
        shape: buttonShape,
        textStyle: inter(15, weight: semiBold),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        minimumSize: const Size(64, 47),
        shape: buttonShape,
        backgroundColor: Colors.white,
        foregroundColor: AppColors.ink,
        side: const BorderSide(color: AppColors.line),
        textStyle: inter(15, weight: semiBold),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.greenDark,
      contentTextStyle: inter(14, weight: FontWeight.w500, color: Colors.white),
      shape: buttonShape,
    ),
    sliderTheme: const SliderThemeData(
      trackHeight: 5,
      activeTrackColor: AppColors.green,
      inactiveTrackColor: AppColors.track,
      trackShape: RoundedRectSliderTrackShape(),
      tickMarkShape: RoundSliderTickMarkShape(tickMarkRadius: 0),
      thumbShape: RingThumb(),
      overlayColor: Colors.transparent,
    ),
  );
}

/// The slider handle of the design: a white circle with a green border.
class RingThumb extends SliderComponentShape {
  const RingThumb();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.square(24);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    context.canvas.drawCircle(center, 12, Paint()..color = AppColors.green);
    context.canvas.drawCircle(center, 10, Paint()..color = Colors.white);
  }
}
