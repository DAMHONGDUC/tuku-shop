import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';

/// Card-shaped placeholders while the list loads: five, left-aligned.
class NotificationsSkeleton extends StatelessWidget {
  const NotificationsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: SDDimension.gutter,
        vertical: SDSpacingConstant.h16,
      ),
      physics: const NeverScrollableScrollPhysics(),
      children: const [
        ListSkeleton(leading: ListSkeletonLeading.avatar, card: true),
      ],
    );
  }
}
