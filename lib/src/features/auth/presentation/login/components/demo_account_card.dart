import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/auth/domain/domain.dart';

class DemoAccountCard extends StatelessWidget {
  const DemoAccountCard({super.key, required this.onUse});

  final VoidCallback onUse;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return SDCard(
      onTap: onUse,
      color: colors.accentSoft,
      padding: EdgeInsets.all(SDSpacingConstant.r16),
      child: Row(
        children: [
          SDIcon(
            Icons.info_outline,
            size: SDIconSize.large,
            color: colors.primary,
          ),
          const SDHorizontalSpacing(),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.loc.login_demo_title,
                  style: SDTextStyle.captionStrong(colors)
                      .copyWith(color: colors.primary),
                ),
                SizedBox(height: SDSpacingConstant.h2),
                Text(
                  '${DemoAccount.email}  ·  ${DemoAccount.password}',
                  style: SDTextStyle.caption(colors)
                      .copyWith(color: colors.ink),
                ),
              ],
            ),
          ),
          Text(
            context.loc.login_demo_fill,
            style: SDTextStyle.captionStrong(colors)
                .copyWith(color: colors.primary),
          ),
        ],
      ),
    );
  }
}
