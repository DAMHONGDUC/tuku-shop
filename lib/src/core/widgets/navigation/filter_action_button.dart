import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';

/// The filter icon for app bars, next to the cart; [activeCount] badges it
/// and tints it with the brand color while filters are on.
class FilterActionButton extends StatelessWidget {
  const FilterActionButton({
    super.key,
    required this.onTap,
    this.activeCount = 0,
  });

  final VoidCallback onTap;
  final int activeCount;

  @override
  Widget build(BuildContext context) {
    return SDRoundButton(
      icon: Icons.tune_rounded,
      label: context.loc.filter_title,
      iconColor: activeCount > 0 ? context.palette.primary : null,
      onTap: onTap,
      badge: activeCount,
    );
  }
}
