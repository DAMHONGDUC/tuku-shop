import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';

/// Three pulsing dots while the other side writes an answer.
class TypingBubble extends StatefulWidget {
  const TypingBubble({super.key});

  @override
  State<TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<TypingBubble>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return Padding(
      padding: EdgeInsets.only(top: SDSpacingConstant.h12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: SDSpacingConstant.w16,
            vertical: SDSpacingConstant.h14,
          ),
          decoration: BoxDecoration(
            color: colors.chip,
            borderRadius: BorderRadius.circular(SDSpacingConstant.r16),
          ),
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 3; i++) ...[
                    if (i > 0) SizedBox(width: SDSpacingConstant.w4),
                    Opacity(
                      // Each dot peaks a third of a cycle after the last.
                      opacity:
                          0.3 +
                          0.7 * (1 - ((_pulse.value * 3 - i) % 3).clamp(0, 1)),
                      child: Container(
                        width: SDSpacingConstant.w6,
                        height: SDSpacingConstant.h6,
                        decoration: BoxDecoration(
                          color: colors.muted,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
