import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/seller/domain/domain.dart';

import 'product_seller_controller.dart';

/// "Sold by": the shop's avatar, name, Official badge and stats, with Chat
/// and View shop. Tapping the card anywhere else opens the shop too.
class ShopSection extends StatelessWidget {
  const ShopSection({super.key, required this.sellerId});

  final String sellerId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProductSellerController>()..load(sellerId),
      child: BlocBuilder<ProductSellerController, ProductSellerState>(
        builder: (context, state) {
          return switch (state.status) {
            ProductSellerStatus.loading => const _Skeleton(),
            ProductSellerStatus.error => SectionError(
              onRetry: () =>
                  context.read<ProductSellerController>().load(sellerId),
            ),
            ProductSellerStatus.loaded => Semantics(
              button: true,
              label: context.loc.pdp_view_shop,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    context.push(ShopRoutes.shopLocation(state.seller!.id)),
                child: _ShopCard(seller: state.seller!),
              ),
            ),
          };
        },
      ),
    );
  }
}

class _ShopCard extends StatelessWidget {
  const _ShopCard({required this.seller});

  final Seller seller;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final loc = context.loc;

    Widget stat(String value, String label) {
      return Expanded(
        child: Column(
          children: [
            Text(value, style: SDTextStyle.amount(colors)),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SDTextStyle.note(colors),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(loc.pdp_sold_by, style: SDTextStyle.bodyStrong(colors)),
        SizedBox(height: SDSpacingConstant.h12),
        Row(
          children: [
            Container(
              width: SDSpacingConstant.w48,
              height: SDSpacingConstant.h48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppFormat.color(seller.colorHex),
                shape: BoxShape.circle,
              ),
              child: Text(
                seller.initials,
                style: SDTextStyle.bodyStrong(colors)
                    .copyWith(color: AppColors.white),
              ),
            ),
            SizedBox(width: SDSpacingConstant.w12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          seller.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SDTextStyle.bodyStrong(colors),
                        ),
                      ),
                      if (seller.isOfficial) ...[
                        SizedBox(width: SDSpacingConstant.w6),
                        TagChip(
                          label: loc.chat_official,
                          color: colors.primary,
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: SDSpacingConstant.h2),
                  Row(
                    children: [
                      SDIcon(
                        Icons.location_on_outlined,
                        size: SDIconSize.small,
                        color: colors.muted,
                      ),
                      SizedBox(width: SDSpacingConstant.w2),
                      Text(seller.location, style: SDTextStyle.caption(colors)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: SDSpacingConstant.h12),
        Row(
          children: [
            stat('★ ${seller.rating.toStringAsFixed(1)}', loc.filter_rating),
            stat('${seller.responseRate}%', loc.pdp_response_rate),
            stat(
              AppFormat.compactCount(seller.followerCount),
              loc.pdp_followers,
            ),
          ],
        ),
        SizedBox(height: SDSpacingConstant.h12),
        Row(
          children: [
            Expanded(
              child: SDButton(
                label: loc.pdp_chat,
                onPressed: () =>
                    context.push(ChatRoutes.threadLocation(seller.id)),
                variant: SDButtonVariant.secondary,
                icon: Icons.chat_bubble_outline_rounded,
              ),
            ),
            SizedBox(width: SDSpacingConstant.w12),
            Expanded(
              child: SDButton(
                label: loc.pdp_view_shop,
                onPressed: () =>
                    context.push(ShopRoutes.shopLocation(seller.id)),
                variant: SDButtonVariant.secondary,
                icon: Icons.storefront_outlined,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SDSkeleton(width: 48, height: 48, radius: 24),
        SizedBox(width: SDSpacingConstant.w12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SDSkeleton(width: 160, height: SDSpacingConstant.h16),
              SizedBox(height: SDSpacingConstant.h8),
              SDSkeleton(width: 100, height: SDSpacingConstant.h16),
            ],
          ),
        ),
      ],
    );
  }
}
