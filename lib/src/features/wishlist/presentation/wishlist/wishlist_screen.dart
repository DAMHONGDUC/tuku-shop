import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';

import 'wishlist_controller.dart';

/// Favorites: saved products, opened from Profile.
class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<WishlistController>()..load(),
      child: const _View(),
    );
  }
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return BlocBuilder<WishlistController, WishlistState>(
      builder: (context, state) {
        final controller = context.read<WishlistController>();
        final empty =
            state.status == WishlistStatus.loaded && state.products.isEmpty;
        return Scaffold(
          backgroundColor: colors.background,
          bottomNavigationBar: empty
              ? SDBottomActions(
                  actions: <Widget>[
                    SDButton(
                      label: context.loc.common_start_shopping,
                      onPressed: () => context.go(HomeRoutes.home.fullPath),
                    ),
                  ],
                )
              : null,
          appBar: AppTopBar(
            title:
                state.status == WishlistStatus.loaded &&
                    state.products.isNotEmpty
                ? context.loc.wishlist_title_count(state.products.length)
                : context.loc.wishlist_title,
          ),
          body: SDRefreshIndicator(
            onRefresh: controller.load,
            child: empty
                ? EmptyScrollView(
                    empty: SDEmptyState(
                      kind: SDEmptyKind.page,
                      icon: Icons.favorite_border,
                      title: context.loc.wishlist_empty_title,
                      body: context.loc.wishlist_empty_message,
                    ),
                  )
                : ListView(
                    padding: EdgeInsets.fromLTRB(
                      SDDimension.gutter,
                      SDSpacingConstant.h8,
                      SDDimension.gutter,
                      MediaQuery.paddingOf(context).bottom +
                          SDSpacingConstant.h24,
                    ),
                    children: [
                      switch (state.status) {
                        WishlistStatus.loading => ProductGrid(
                          itemCount: 0,
                          trailingSkeletons: 4,
                          itemBuilder: (_, _) {
                            return const SizedBox.shrink();
                          },
                        ),
                        WishlistStatus.error => SectionError(
                          onRetry: controller.load,
                        ),
                        WishlistStatus.loaded => ProductGrid(
                          itemCount: state.products.length,
                          itemBuilder: (context, index) {
                            final product = state.products[index];
                            return ProductTile(
                              imageUrl: product.imageUrl,
                              name: product.name,
                              brand: product.brand,
                              price: product.price,
                              originalPrice: product.originalPrice,
                              rating: product.averageRating,
                              soldCount: product.purchaserCount,
                              isFavorite: true,
                              isSoldOut: !product.isInStock,
                              onFavoriteTap: () =>
                                  controller.remove(product.id),
                              onTap: () => context.push(
                                ProductRoutes.productDetailLocation(product.id),
                              ),
                            );
                          },
                        ),
                      },
                    ],
                  ),
          ),
        );
      },
    );
  }
}
