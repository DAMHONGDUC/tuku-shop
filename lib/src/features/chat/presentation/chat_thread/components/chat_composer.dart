import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';

/// Quick questions and the message field with Send, pinned under the
/// thread. Sits at safe area + 4, and right above the keyboard.
class ChatComposer extends StatefulWidget {
  const ChatComposer({
    super.key,
    required this.quickQuestions,
    required this.onSend,
    required this.enabled,
    required this.isSending,
  });

  final List<String> quickQuestions;

  /// Returns whether the message went out; the field clears only then.
  final Future<bool> Function(String text) onSend;
  final bool enabled;
  final bool isSending;

  @override
  State<ChatComposer> createState() => _ChatComposerState();
}

class _ChatComposerState extends State<ChatComposer> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    if (!widget.enabled) return;
    final sent = await widget.onSend(text);
    if (sent && mounted && _text.text.trim() == text.trim()) _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final loc = context.loc;
    // The keyboard takes the safe area; otherwise sit on it + 4.
    final keyboardUp = MediaQuery.viewInsetsOf(context).bottom > 0;
    final ready = widget.enabled && !widget.isSending;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      padding: EdgeInsets.only(
        top: SDSpacingConstant.h8,
        bottom: keyboardUp
            ? SDSpacingConstant.h8
            : (MediaQuery.viewPaddingOf(context).bottom +
                  SDDimension.bottomEdge),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: SDDimension.touchTarget,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: SDDimension.gutter),
              itemCount: widget.quickQuestions.length,
              separatorBuilder: (_, _) {
                return SizedBox(width: SDSpacingConstant.w8);
              },
              itemBuilder: (context, i) {
                return SDDimmed(
                  enabled: ready,
                  child: SDChoiceChip(
                    label: widget.quickQuestions[i],
                    selected: false,
                    onTap: () => _send(widget.quickQuestions[i]),
                  ),
                );
              },
            ),
          ),
          SizedBox(height: SDSpacingConstant.h8),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: SDDimension.gutter),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: SDTextField(
                    controller: _text,
                    hint: loc.support_input_hint,
                    enabled: widget.enabled,
                    minLines: 1,
                    maxLines: 4,
                    capitalize: true,
                  ),
                ),
                SizedBox(width: SDSpacingConstant.w8),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _text,
                  builder: (context, value, _) {
                    final ready =
                        widget.enabled &&
                        !widget.isSending &&
                        value.text.trim().isNotEmpty;
                    if (widget.isSending) {
                      return SizedBox.square(
                        dimension: SDDimension.touchTarget,
                        child: const Center(child: SDLoading()),
                      );
                    }

                    return SDRoundButton(
                      icon: Icons.send_rounded,
                      label: loc.support_send,
                      iconColor: ready ? colors.primary : null,
                      onTap: ready ? () => _send(value.text) : null,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
