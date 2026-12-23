import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/seller/domain/domain.dart';

import 'shop_header_controller.dart';

/// The shop page cover: the shop's color as a gradient, its avatar, name,
/// Official badge and city, Follow and Chat, and four stats.
class ShopHeader extends StatelessWidget {
  const ShopHeader({super.key, required this.sellerId});

  final String sellerId;

  /// Cover height under the status bar, toolbar included.
  static const double coverHeight = kToolbarHeight + 156;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + kToolbarHeight;

    return BlocBuilder<ShopHeaderController, ShopHeaderState>(
      builder: (context, state) {
        final seller = state.seller;
        final base = seller == null
            ? AppColors.brand
            : AppFormat.color(seller.colorHex);

        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [base, Color.lerp(base, AppColors.ink, 0.45)!],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              SDDimension.gutter,
              top,
              SDDimension.gutter,
              SDSpacingConstant.h16,
            ),
            child: switch (state.status) {
              ShopHeaderStatus.loading => const _Skeleton(),
              ShopHeaderStatus.error => Center(
                child: SDButton(
                  label: context.loc.common_retry,
                  icon: Icons.refresh_rounded,
                  size: SDButtonSize.small,
                  variant: SDButtonVariant.secondary,
                  onPressed: () =>
                      context.read<ShopHeaderController>().load(sellerId),
                ),
              ),
              ShopHeaderStatus.loaded => _Content(
                seller: seller!,
                productCount: state.productCount,
                isTogglingFollow: state.isTogglingFollow,
              ),
            },
          ),
        );
      },
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.seller,
    required this.productCount,
    required this.isTogglingFollow,
  });

  final Seller seller;
  final int? productCount;
  final bool isTogglingFollow;

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    const white = AppColors.white;
    final dim = white.withValues(alpha: 0.75);

    Widget stat(String value, String label) {
      return Expanded(
        child: Column(
          children: [
            Text(
              value,
              style: SDTextStyle.amount(context.palette).copyWith(color: white),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SDTextStyle.note(context.palette).copyWith(color: dim),
            ),
          ],
        ),
      );
    }

    Widget divider() {
      return Container(
        width: 1,
        height: SDSpacingConstant.h24,
        color: white.withValues(alpha: 0.2),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Row(
          children: [
            Container(
              padding: EdgeInsets.all(SDSpacingConstant.r3),
              decoration: const BoxDecoration(
                color: white,
                shape: BoxShape.circle,
              ),
              child: CircleAvatar(
                radius: 28,
                backgroundColor: AppFormat.color(seller.colorHex),
                child: Text(
                  seller.initials,
                  style: SDTextStyle.title(context.palette)
                      .copyWith(color: white),
                ),
              ),
            ),
            SizedBox(width: SDSpacingConstant.w12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    seller.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SDTextStyle.title(context.palette)
                        .copyWith(color: white),
                  ),
                  SizedBox(height: SDSpacingConstant.h4),
                  Row(
                    children: [
                      if (seller.isOfficial) ...[
                        TagChip(label: loc.chat_official, color: white),
                        SizedBox(width: SDSpacingConstant.w6),
                      ],
                      SDIcon(
                        Icons.location_on_outlined,
                        size: SDIconSize.small,
                        color: dim,
                      ),
                      SizedBox(width: SDSpacingConstant.w2),
                      Flexible(
                        child: Text(
                          seller.location,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SDTextStyle.caption(context.palette)
                              .copyWith(color: dim),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(width: SDSpacingConstant.w8),
            Column(
              children: [
                _HeaderButton(
                  label: seller.isFollowed
                      ? loc.shop_following
                      : loc.shop_follow,
                  icon: seller.isFollowed
                      ? Icons.check_rounded
                      : Icons.add_rounded,
                  filled: !seller.isFollowed,
                  isLoading: isTogglingFollow,
                  onTap: context.read<ShopHeaderController>().toggleFollow,
                ),
                SizedBox(height: SDSpacingConstant.h8),
                _HeaderButton(
                  label: loc.pdp_chat,
                  icon: Icons.chat_bubble_outline_rounded,
                  onTap: () =>
                      context.push(ChatRoutes.threadLocation(seller.id)),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: SDSpacingConstant.h16),
        Row(
          children: [
            stat('★ ${seller.rating.toStringAsFixed(1)}', loc.filter_rating),
            divider(),
            stat(productCount?.toString() ?? '–', loc.shop_stat_products),
            divider(),
            stat(
              AppFormat.compactCount(seller.followerCount),
              loc.pdp_followers,
            ),
            divider(),
            stat('${seller.responseRate}%', loc.pdp_response_rate),
          ],
        ),
      ],
    );
  }
}

/// A compact pill on the cover: white fill (Follow) or white outline.
class _HeaderButton extends StatelessWidget {
  const _HeaderButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.filled = false,
    this.isLoading = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    const white = AppColors.white;
    final fg = filled ? AppColors.ink : white;

    return SizedBox(
      width: 104,
      height: SDSpacingConstant.h32,
      child: Material(
        color: filled ? white : Colors.transparent,
        shape: StadiumBorder(
          side: BorderSide(color: white.withValues(alpha: filled ? 1 : 0.7)),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: isLoading ? null : onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                SDLoading(color: fg)
              else
                SDIcon(icon, size: SDIconSize.small, color: fg),
              SizedBox(width: SDSpacingConstant.w4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SDTextStyle.captionStrong(context.palette)
                      .copyWith(color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Row(
          children: [
            SDSkeleton(width: 60, height: 60, radius: 30),
            SizedBox(width: SDSpacingConstant.w12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SDSkeleton(width: 160, height: SDSpacingConstant.h20),
                  SizedBox(height: SDSpacingConstant.h8),
                  SDSkeleton(width: 100, height: SDSpacingConstant.h16),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: SDSpacingConstant.h16),
        SDSkeleton(height: SDSpacingConstant.h32),
      ],
    );
  }
}
