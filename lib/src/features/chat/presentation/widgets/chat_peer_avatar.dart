import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/seller/domain/domain.dart';

/// A shop's initials on its color, or the support desk's headset.
class ChatPeerAvatar extends StatelessWidget {
  const ChatPeerAvatar({super.key, this.seller, this.size});

  /// Null for the support desk.
  final Seller? seller;

  /// Null is the size of a list row.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final shop = seller;
    final double side = size ?? SDSpacingConstant.r48;

    return Container(
      width: side,
      height: side,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: shop == null
            ? colors.accentSoft
            : AppFormat.color(shop.colorHex),
        shape: BoxShape.circle,
      ),
      child: shop == null
          ? SDIcon(
              Icons.support_agent_rounded,
              size: SDIconSize.large,
              color: colors.primary,
            )
          : Text(
              shop.initials,
              style: SDTextStyle.bodyStrong(colors)
                  .copyWith(color: AppColors.white, fontSize: side * 0.34),
            ),
    );
  }
}
