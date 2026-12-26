import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The line icons of the design. The shapes are copied from the prototype
/// (docs/design/GigGuard_App_Prototype.html) and drawn on a 24 x 24 grid.
class AppIcons {
  static const trend = '<path d="M3 17l6-6 4 4 7-8"/><path d="M15 7h5v5"/>';
  static const home = '<path d="M4 10.5 12 4l8 6.5V20h-5.5v-5.5h-5V20H4z"/>';
  static const wallet =
      '<rect x="3" y="6" width="18" height="13" rx="2.5"/>'
      '<path d="M16 12.5h2"/><path d="M3 9.5h18"/>';
  static const people =
      '<circle cx="9" cy="8.5" r="3"/>'
      '<path d="M3.5 19c.6-3 2.8-4.8 5.5-4.8s4.9 1.8 5.5 4.8"/>'
      '<path d="M16 6a3 3 0 0 1 0 5.6"/>'
      '<path d="M17.5 14.6c1.6.6 2.6 2.1 3 4.4"/>';
  static const plus = '<path d="M12 5v14M5 12h14"/>';
  static const bell =
      '<path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15z"/>'
      '<path d="M10 20.5a2 2 0 0 0 4 0"/>';
  static const search =
      '<circle cx="11" cy="11" r="6.5"/><path d="M16 16l4 4"/>';
  static const shield =
      '<path d="M12 3.5 19 6v5.5c0 4.3-2.9 7.4-7 9-4.1-1.6-7-4.7-7-9V6z"/>';
  static const warning =
      '<path d="M12 4 2.8 19.5h18.4z"/><path d="M12 10v4.2"/>'
      '<circle cx="12" cy="17" r=".6"/>';
  static const back = '<path d="M14.5 6l-6 6 6 6"/>';
  static const forward = '<path d="M9.5 6l6 6-6 6"/>';
  static const person =
      '<circle cx="12" cy="8.5" r="3.5"/>'
      '<path d="M5 20c.8-3.6 3.6-5.6 7-5.6s6.2 2 7 5.6"/>';
  static const tag =
      '<path d="M3.5 12.2V4.5a1 1 0 0 1 1-1h7.7l8.3 8.3a1.2 1.2 0 0 1 0 '
      '1.7l-6.3 6.3a1.2 1.2 0 0 1-1.7 0z"/><circle cx="8" cy="8" r="1.4"/>';
  static const calendar =
      '<rect x="3.5" y="5" width="17" height="15" rx="2"/>'
      '<path d="M3.5 9.5h17M8 3v4M16 3v4"/>';
  static const note =
      '<path d="M5 4h10l4 4v12H5z"/>'
      '<path d="M14.5 4v4.5H19M8.5 12.5h7M8.5 16h5"/>';
  static const invoice =
      '<path d="M6 3.5h8.5L18.5 7.5V20.5H6z"/>'
      '<path d="M14 3.5V8h4.5M9 12h6M9 15.5h6"/>';
  static const briefcase =
      '<rect x="3" y="7" width="18" height="12" rx="2"/>'
      '<path d="M9 7V5.5A1.5 1.5 0 0 1 10.5 4h3A1.5 1.5 0 0 1 15 5.5V7"/>'
      '<path d="M3 12.5h18"/>';
  static const fuel =
      '<path d="M5 20V5.5A1.5 1.5 0 0 1 6.5 4h6A1.5 1.5 0 0 1 14 5.5V20"/>'
      '<path d="M4 20h11"/>'
      '<path d="M14 9h2.5a1.5 1.5 0 0 1 1.5 1.5v6a1.5 1.5 0 0 0 3 0V8l-3-3"/>'
      '<path d="M7.5 8h4"/>';
  static const food =
      '<path d="M4 11h16a8 8 0 0 1-16 0z"/>'
      '<path d="M8 4.5c0 1.5 1.5 1.5 1.5 3M12 4.5c0 1.5 1.5 1.5 1.5 3"/>';
  static const wifi =
      '<path d="M2.5 9a14 14 0 0 1 19 0"/>'
      '<path d="M5.5 12.5a9.5 9.5 0 0 1 13 0"/>'
      '<path d="M8.7 16a5 5 0 0 1 6.6 0"/><circle cx="12" cy="19" r=".8"/>';
}

/// Draws one of the [AppIcons] in any size and colour.
class AppIcon extends StatelessWidget {
  final String shape;
  final double size;
  final Color color;
  final double strokeWidth;
  const AppIcon(
    this.shape, {
    super.key,
    this.size = 18,
    this.color = const Color(0xFF18231E),
    this.strokeWidth = 1.7,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
      'fill="none" stroke="#000" stroke-width="$strokeWidth" '
      'stroke-linecap="round" stroke-linejoin="round">$shape</svg>',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}
