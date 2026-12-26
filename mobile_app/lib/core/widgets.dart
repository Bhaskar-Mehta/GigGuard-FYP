import 'package:material_ui/material_ui.dart';

import 'formatting.dart';
import 'icons.dart';
import 'theme.dart';

// ---------- Page parts ----------

/// Space around the content of every page.
const pagePadding = EdgeInsets.fromLTRB(20, 8, 20, 24);

/// Small grey capital text, for example "INCOME VS SPENDING".
class SectionLabel extends StatelessWidget {
  final String text;
  final Color color;
  final double size;
  const SectionLabel(
    this.text, {
    super.key,
    this.color = AppColors.muted,
    this.size = 11,
  });

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: inter(size, weight: semiBold, color: color, spacing: 1.4),
  );
}

/// Top of a tab: small label, big Lora heading, buttons on the right.
class PageHeader extends StatelessWidget {
  final String label;
  final String title;
  final List<Widget> actions;
  const PageHeader({
    super.key,
    required this.label,
    required this.title,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 5),
              SectionLabel(label),
              const SizedBox(height: 6),
              Text(title, style: lora(28)),
            ],
          ),
        ),
        for (final action in actions) ...[const SizedBox(width: 8), action],
      ],
    );
  }
}

/// Top of a form page: "< Back", a title in the middle, a label on the right.
class BackHeader extends StatelessWidget {
  final String? title;
  final Widget? trailing;
  final VoidCallback? onBack; // default: close the page
  const BackHeader({super.key, this.title, this.trailing, this.onBack});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (title != null) Text(title!, style: inter(16, weight: semiBold)),
          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: onBack ?? () => Navigator.maybePop(context),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppIcon(
                    AppIcons.back,
                    size: 20,
                    color: AppColors.muted,
                  ),
                  Text(' Back', style: inter(15, color: AppColors.muted)),
                ],
              ),
            ),
          ),
          if (trailing != null)
            Align(alignment: Alignment.centerRight, child: trailing),
        ],
      ),
    );
  }
}

/// White square button with an icon (bell, search, account).
class SquareIcon extends StatelessWidget {
  final String icon;
  final bool showDot; // small red dot: something needs attention
  const SquareIcon(this.icon, {super.key, this.showDot = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          AppIcon(icon, size: 20),
          if (showDot)
            const Positioned(
              top: 8,
              right: 9,
              child: CircleAvatar(radius: 3.5, backgroundColor: AppColors.red),
            ),
        ],
      ),
    );
  }
}

/// Green text that can be tapped, for example "Analytics".
class TextLink extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final double size;
  const TextLink(this.text, {super.key, required this.onTap, this.size = 13});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        text,
        style: inter(size, weight: semiBold, color: AppColors.green),
      ),
    ),
  );
}

// ---------- Cards ----------

/// White rounded card.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final double marginTop;
  final Color color;
  final Color borderColor;
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.marginTop = 12,
    this.color = Colors.white,
    this.borderColor = AppColors.line,
  });

  /// A card that holds [ListRow]s, with a thin line between them.
  AppCard.rows({super.key, required List<Widget> rows, this.marginTop = 12})
    : padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      color = Colors.white,
      borderColor = AppColors.line,
      child = Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.divider),
            rows[i],
          ],
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: marginTop),
      child: Material(
        color: color,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: borderColor),
        ),
        child: SizedBox(
          width: double.infinity,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// One line in a card: icon, two texts and something on the right.
class ListRow extends StatelessWidget {
  final Widget? leading;
  final Widget title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  const ListRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  /// Bold title above grey text (activity, invoices, switches).
  ListRow.text({
    super.key,
    this.leading,
    required String title,
    String? subtitle,
    this.trailing,
    this.onTap,
  }) : title = Text(
         title,
         maxLines: 1,
         overflow: TextOverflow.ellipsis,
         style: inter(14, weight: semiBold),
       ),
       subtitle = subtitle == null
           ? null
           : Text(subtitle, style: inter(12, color: AppColors.muted));

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title,
                  if (subtitle != null) ...[
                    const SizedBox(height: 1),
                    subtitle!,
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
      ),
    );
  }
}

/// Coloured rounded square with an icon, at the start of a row.
class IconBox extends StatelessWidget {
  final String icon;
  final Color color;
  final Color background;
  const IconBox(
    this.icon, {
    super.key,
    this.color = AppColors.green,
    this.background = AppColors.greenSoft,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(11),
      ),
      child: AppIcon(icon, color: color),
    );
  }
}

/// Small rounded label, for example "Overdue" or "High risk".
class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final Color background;
  const Pill(
    this.text, {
    super.key,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: inter(11, weight: semiBold, color: color),
      ),
    );
  }
}

/// Thin horizontal bar; [value] goes from 0 to 1.
class ThinBar extends StatelessWidget {
  final double value;
  final Color color;
  const ThinBar(this.value, {super.key, this.color = AppColors.green});

  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
    value: value.clamp(0, 1).toDouble(),
    minHeight: 6,
    borderRadius: BorderRadius.circular(6),
    color: color,
    backgroundColor: AppColors.track,
  );
}

/// Centred grey text for an empty list.
class EmptyMessage extends StatelessWidget {
  final String text;
  const EmptyMessage(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 20),
    child: Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: inter(13, color: AppColors.muted, height: 1.45),
      ),
    ),
  );
}

// ---------- Controls ----------

/// "Income | Expense" style selector. [options] maps each value to its text.
class SegmentControl<T> extends StatelessWidget {
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChanged;
  const SegmentControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.segment,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final MapEntry(:key, :value) in options.entries)
            Expanded(
              child: Semantics(
                button: true,
                selected: key == selected,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(key),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    alignment: Alignment.center,
                    decoration: key != selected
                        ? null
                        : BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(9),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x14000000),
                                offset: Offset(0, 1),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                    child: Text(
                      value,
                      style: inter(
                        13,
                        weight: semiBold,
                        color: key == selected
                            ? AppColors.ink
                            : AppColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// On/off switch, 46 x 28 as in the design.
class AppSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const AppSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 46,
          height: 28,
          padding: const EdgeInsets.all(3),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          decoration: BoxDecoration(
            color: value ? AppColors.green : AppColors.switchOff,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x33000000),
                  offset: Offset(0, 1),
                  blurRadius: 3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-width button: green, or white when [outlined]. Shows a spinner (and
/// can't be pressed) while [busy].
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final Widget? icon;
  final bool outlined;
  final bool busy;
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.outlined = false,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = busy
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[icon!, const SizedBox(width: 8)],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );
    final action = busy ? null : onPressed;
    return SizedBox(
      width: double.infinity,
      child: outlined
          ? OutlinedButton(onPressed: action, child: content)
          : FilledButton(onPressed: action, child: content),
    );
  }
}

/// White plus sign for green buttons.
const whitePlus = AppIcon(AppIcons.plus, color: Colors.white, strokeWidth: 2);

/// For an input without a box around it, as on the add entry screen.
InputDecoration plainInput(String hint, TextStyle hintStyle) => InputDecoration(
  isCollapsed: true,
  filled: false,
  contentPadding: EdgeInsets.zero,
  border: InputBorder.none,
  enabledBorder: InputBorder.none,
  focusedBorder: InputBorder.none,
  hintText: hint,
  hintStyle: hintStyle,
  counterText: '',
);

/// An input with its small capital label above it.
class LabeledField extends StatelessWidget {
  final String label;
  final Widget child;
  final double marginTop;
  const LabeledField(
    this.label, {
    super.key,
    required this.child,
    this.marginTop = 17,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: marginTop),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [SectionLabel(label), const SizedBox(height: 10), child],
    ),
  );
}

/// A form field that opens the date picker when tapped.
class DateField extends StatelessWidget {
  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final String? errorText;
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      label,
      child: InkWell(
        onTap: () async {
          final picked = await pickDate(context, value);
          if (picked != null) onChanged(picked);
        },
        child: InputDecorator(
          decoration: InputDecoration(errorText: errorText),
          child: Row(
            children: [
              Expanded(child: Text(formatDate(value), style: inter(14.5))),
              const AppIcon(AppIcons.calendar, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- Messages and dialogs ----------

/// Red box shown inside a form when the API returns an error.
class ErrorBox extends StatelessWidget {
  final String message;
  const ErrorBox(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.redSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(message, style: inter(13.5, color: AppColors.red)),
    );
  }
}

/// Short message at the bottom of the screen.
void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<DateTime?> pickDate(BuildContext context, DateTime value) =>
    showDatePicker(
      context: context,
      initialDate: value,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

/// Bottom sheet with a list of choices. Returns the chosen option's value in
/// a one-item record, or null when the sheet was closed without choosing.
/// (The value itself may be null, for example for "No client".)
Future<(T,)?> pickFromList<T>(
  BuildContext context, {
  required String title,
  required Map<T, String> options,
  required T? selected,
}) {
  return showModalBottomSheet<(T,)>(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: lora(20)),
            AppCard.rows(
              rows: [
                for (final MapEntry(:key, :value) in options.entries)
                  ListRow.text(
                    title: value,
                    trailing: key == selected
                        ? const Icon(
                            Icons.check,
                            size: 18,
                            color: AppColors.green,
                          )
                        : null,
                    onTap: () => Navigator.pop(context, (key,)),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// Ask "are you sure?". Returns true only when the user confirms.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title, style: lora(20)),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return answer ?? false;
}
