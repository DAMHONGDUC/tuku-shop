import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';

/// − value + with 36 pt targets; ends disable at [min] and [max].
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 10,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    Widget button(IconData icon, bool enabled, int next, String label) {
      return Semantics(
        button: true,
        enabled: enabled,
        label: label,
        child: InkWell(
          onTap: enabled ? () => onChanged(next) : null,
          borderRadius: BorderRadius.circular(SDSpacingConstant.r8),
          child: SizedBox.square(
            dimension: SDSpacingConstant.r36,
            child: Icon(
              icon,
              size: SDSpacingConstant.r16,
              color: enabled ? colors.ink : colors.muted.withValues(alpha: 0.4),
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: colors.line),
        borderRadius: BorderRadius.circular(SDSpacingConstant.r12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(Icons.remove, value > min, value - 1, '−'),
          SizedBox(
            width: SDSpacingConstant.w28,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: SDTextStyle.amount(colors),
            ),
          ),
          button(Icons.add, value < max, value + 1, '+'),
        ],
      ),
    );
  }
}
