import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';

/// Six boxes for the code from the email.
///
/// The boxes are only a picture: on top of them lies one invisible text field.
/// That way typing, backspace and pasting the whole code just work.
class CodeInput extends StatefulWidget {
  final TextEditingController controller;
  final VoidCallback? onCompleted; // called when the sixth digit is typed
  const CodeInput({super.key, required this.controller, this.onCompleted});

  @override
  State<CodeInput> createState() => _CodeInputState();
}

class _CodeInputState extends State<CodeInput> {
  static const _length = 6;
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            // Redraw the boxes when the text or the focus changes.
            ExcludeSemantics(
              child: ListenableBuilder(
                listenable: Listenable.merge([widget.controller, _focus]),
                builder: (context, _) => Row(
                  children: [
                    for (var i = 0; i < _length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(child: _box(i)),
                    ],
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: TextField(
                key: const Key('code'),
                controller: widget.controller,
                focusNode: _focus,
                autofocus: true,
                expands: true,
                maxLines: null,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[0-9]')),
                  LengthLimitingTextInputFormatter(_length),
                ],
                showCursor: false,
                style: const TextStyle(color: Colors.transparent),
                decoration: plainInput(
                  '',
                  const TextStyle(),
                ).copyWith(semanticCounterText: '', hintText: null),
                onChanged: (text) {
                  if (text.length == _length) widget.onCompleted?.call();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _box(int i) {
    final text = widget.controller.text;
    final isNext = _focus.hasFocus && i == text.length;
    return Container(
      height: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isNext || i < text.length ? AppColors.green : AppColors.line,
          width: isNext ? 2 : 1,
        ),
      ),
      child: i < text.length ? Text(text[i], style: lora(24)) : null,
    );
  }
}
