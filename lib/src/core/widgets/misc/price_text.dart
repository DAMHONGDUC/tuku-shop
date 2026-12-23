import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';

/// A price with tabular figures and, when on sale, the struck-through
/// original beside it.
class PriceText extends StatelessWidget {
  const PriceText({
    super.key,
    required this.price,
    this.originalPrice,
    this.style,
  });

  final double price;
  final double? originalPrice;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final onSale = originalPrice != null && originalPrice! > price;
    final base = (style ?? SDTextStyle.bodyStrong(colors)).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
      color: onSale ? colors.danger : colors.ink,
    );

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: AppFormat.price(price), style: base),
          if (onSale) ...[
            const TextSpan(text: '  '),
            TextSpan(
              text: AppFormat.price(originalPrice!),
              style: SDTextStyle.caption(colors).copyWith(
                decoration: TextDecoration.lineThrough,
                fontFeatures: SDTextStyle.tabular,
              ),
            ),
          ],
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
