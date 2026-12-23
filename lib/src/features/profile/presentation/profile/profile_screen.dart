import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/auth/domain/domain.dart';
import 'package:tuku_shop/src/features/settings/presentation/locale_controller.dart';
import 'package:tuku_shop/src/features/settings/presentation/theme_mode_controller.dart';

import 'favorites_preview/favorites_preview_controller.dart';
import 'profile_controller.dart';

/// The Profile tab: who you are, your orders, favorites and cart at a
/// glance, and settings. Each card loads on its own.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ProfileController>()..load()),
        BlocProvider(
          create: (_) => getIt<FavoritesPreviewController>()..load(),
        ),
      ],
      child: const _View(),
    );
  }
}

class _View extends StatelessWidget {
  const _View();

  Future<void> _confirmReset(BuildContext context) async {
    final controller = context.read<ProfileController>();
    final ok = await SDConfirmDialog(
      title: context.loc.profile_reset_title,
      body: context.loc.profile_reset_message,
      confirmLabel: context.loc.profile_reset_confirm,
      cancelLabel: context.loc.common_cancel,
    ).show(context);
    if (ok) controller.resetDemoData();
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final controller = context.read<ProfileController>();
    final ok = await SDConfirmDialog(
      title: context.loc.profile_logout_title,
      body: context.loc.profile_logout_message,
      confirmLabel: context.loc.profile_logout,
      cancelLabel: context.loc.common_cancel,
    ).show(context);
    if (ok) controller.logout();
  }

  Future<void> _pickTheme(BuildContext context) async {
    final ThemeModeController controller = context.read<ThemeModeController>();
    final mode = await _pick<ThemeMode>(
      context,
      title: context.loc.profile_theme,
      current: controller.state,
      options: {
        ThemeMode.system: context.loc.profile_theme_system,
        ThemeMode.light: context.loc.profile_theme_light,
        ThemeMode.dark: context.loc.profile_theme_dark,
      },
    );
    if (mode != null) controller.select(mode);
  }

  Future<void> _pickLanguage(BuildContext context) async {
    final controller = context.read<LocaleController>();
    final code = await _pick<String>(
      context,
      title: context.loc.profile_language,
      current: controller.state?.languageCode ?? 'system',
      options: {
        'system': context.loc.profile_theme_system,
        'en': 'English',
        'vi': 'Tiếng Việt',
      },
    );
    if (code != null) controller.select(code == 'system' ? null : code);
  }

  /// A bottom sheet of radio options; returns the picked value.
  Future<T?> _pick<T>(
    BuildContext context, {
    required String title,
    required T current,
    required Map<T, String> options,
  }) {
    return SDOptionSheet<T>(
      title: title,
      options: <SDOption<T>>[
        for (final MapEntry<T, String> entry in options.entries)
          SDOption<T>(entry.key, entry.value),
      ],
      selected: current,
    ).show(
      context,
      closeLabel: MaterialLocalizations.of(context).closeButtonTooltip,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final loc = context.loc;

    return BlocConsumer<ProfileController, ProfileState>(
      listenWhen: (a, b) =>
          a.resets != b.resets ||
          a.loggedOut != b.loggedOut ||
          a.logoutFailed != b.logoutFailed,
      listener: (context, state) {
        if (state.loggedOut) {
          // Splash finds no session and routes to login.
          context.go(SplashRoutes.splash.fullPath);
        } else if (state.logoutFailed) {
          SDNotice(
            message: loc.logout_failed,
            kind: SDNoticeKind.error,
          ).show(context);
        } else {
          SDNotice(message: loc.profile_reset_done).show(context);
        }
      },
      builder: (context, state) {
        final ThemeMode themeMode = context.watch<ThemeModeController>().state;
        final locale = context.watch<LocaleController>().state;
        final controller = context.read<ProfileController>();
        final favorites = context.read<FavoritesPreviewController>();
        final cartCount = CartCountScope.of(context);

        return Scaffold(
          backgroundColor: colors.background,
          appBar: AppTopBar(title: loc.nav_profile, large: true),
          body: SDRefreshIndicator(
            onRefresh: () => Future.wait([controller.load(), favorites.load()]),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                SDDimension.gutter,
                SDSpacingConstant.h8,
                SDDimension.gutter,
                SDDimension.navClearance(context),
              ),
              children: [
                _MemberCard(state: state),
                SizedBox(height: SDSpacingConstant.h16),
                _OrdersCard(state: state),
                SizedBox(height: SDSpacingConstant.h16),
                const _FavoritesCard(),
                SizedBox(height: SDSpacingConstant.h24),
                SDSectionHeader(loc.profile_shopping),
                SizedBox(height: SDSpacingConstant.h8),
                _Group(
                  children: [
                    _Item(
                      icon: Icons.shopping_bag_outlined,
                      label: loc.cart_title,
                      value: cartCount > 0
                          ? loc.common_items_count(cartCount)
                          : loc.profile_bag_empty,
                      onTap: () => context.push(CartRoutes.cart.fullPath),
                    ),
                    _Item(
                      icon: Icons.favorite_border_rounded,
                      label: loc.wishlist_title,
                      onTap: () =>
                          context.push(WishlistRoutes.wishlist.fullPath),
                    ),
                    _Item(
                      icon: Icons.location_on_outlined,
                      label: loc.address_book_title,
                      onTap: () =>
                          context.push(AddressRoutes.addresses.fullPath),
                    ),
                    _Item(
                      icon: Icons.support_agent_rounded,
                      label: loc.support_title,
                      value: loc.support_entry,
                      onTap: () => context.push(ChatRoutes.supportLocation()),
                    ),
                  ],
                ),
                SizedBox(height: SDSpacingConstant.h24),
                SDSectionHeader(loc.profile_settings),
                SizedBox(height: SDSpacingConstant.h8),
                _Group(
                  children: [
                    _Item(
                      icon: Icons.dark_mode_outlined,
                      label: loc.profile_theme,
                      value: switch (themeMode) {
                        ThemeMode.light => loc.profile_theme_light,
                        ThemeMode.dark => loc.profile_theme_dark,
                        ThemeMode.system => loc.profile_theme_system,
                      },
                      onTap: () => _pickTheme(context),
                    ),
                    _Item(
                      icon: Icons.translate_rounded,
                      label: loc.profile_language,
                      value: switch (locale?.languageCode) {
                        'en' => 'English',
                        'vi' => 'Tiếng Việt',
                        _ => loc.profile_theme_system,
                      },
                      onTap: () => _pickLanguage(context),
                    ),
                    _Item(
                      icon: Icons.restart_alt_rounded,
                      label: loc.profile_reset,
                      trailing: state.isResetting ? const SDLoading() : null,
                      onTap: () => _confirmReset(context),
                    ),
                  ],
                ),
                SizedBox(height: SDSpacingConstant.h16),
                _Group(
                  children: [
                    _Item(
                      icon: Icons.logout_rounded,
                      label: loc.profile_logout,
                      danger: true,
                      onTap: () => _confirmLogout(context),
                    ),
                  ],
                ),
                SizedBox(height: SDSpacingConstant.h16),
                Center(
                  child: Text(
                    '${AppConstants.appName} · ${loc.profile_demo_note}',
                    style: SDTextStyle.caption(colors),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A brand-purple "membership card" (the app icon's gradient): who you are,
/// and three counters that open favorites, the cart and orders.
class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.state});

  final ProfileState state;

  static String initials(String name) => name
      .split(' ')
      .where((p) => p.isNotEmpty)
      .take(2)
      .map((p) => p[0].toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final loc = context.loc;
    // White on the brand gradient in both themes.
    const ink = AppColors.white;
    final user = state.user;
    final favorites = context.select<FavoritesPreviewController, int?>(
      (c) => c.state.status == FavoritesPreviewStatus.loaded
          ? c.state.total
          : null,
    );
    final orders = state.countsStatus == ProfileSectionStatus.loaded
        ? state.counts.values.fold<int>(0, (sum, n) => sum + n)
        : null;

    final Widget identity;
    if (state.userStatus == ProfileSectionStatus.loading && user == null) {
      identity = Row(
        children: [
          SDSkeleton(width: 56, height: 56, radius: 28),
          SizedBox(width: SDSpacingConstant.w16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SDSkeleton(width: 140, height: SDSpacingConstant.h20),
                SizedBox(height: SDSpacingConstant.h8),
                SDSkeleton(width: 180, height: SDSpacingConstant.h16),
              ],
            ),
          ),
        ],
      );
    } else if (user == null) {
      identity = SectionError(
        onRetry: context.read<ProfileController>().loadUser,
      );
    } else {
      identity = InkWell(
        borderRadius: BorderRadius.circular(SDSpacingConstant.r12),
        onTap: () async {
          final updated = await context.push<UserEntity>(
            ProfileRoutes.editProfile.fullPath,
          );
          if (updated != null && context.mounted) {
            context.read<ProfileController>().showUser(updated);
          }
        },
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(SDSpacingConstant.r3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ink, width: 1.5),
              ),
              child: CircleAvatar(
                radius: 26,
                backgroundColor: ink,
                child: Text(
                  initials(user.fullName),
                  style: SDTextStyle.title(colors)
                      .copyWith(color: AppColors.brand),
                ),
              ),
            ),
            SizedBox(width: SDSpacingConstant.w16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SDTextStyle.title(colors).copyWith(color: ink),
                  ),
                  SizedBox(height: SDSpacingConstant.h2),
                  Text(
                    user.email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SDTextStyle.caption(colors)
                        .copyWith(color: ink.withValues(alpha: 0.7)),
                  ),
                ],
              ),
            ),
            SDIcon(Icons.edit_outlined, color: ink.withValues(alpha: 0.7)),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(SDSpacingConstant.r16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.brandLight, AppColors.brandDeep],
        ),
        borderRadius: BorderRadius.circular(UIConstants.cardRadius),
      ),
      child: Column(
        children: [
          identity,
          SizedBox(height: SDSpacingConstant.h16),
          const SDDivider(),
          SizedBox(height: SDSpacingConstant.h8),
          Row(
            children: [
              _Stat(
                value: favorites,
                label: loc.wishlist_title,
                onTap: () => context.push(WishlistRoutes.wishlist.fullPath),
              ),
              _Stat(
                value: CartCountScope.of(context),
                label: loc.cart_title,
                onTap: () => context.push(CartRoutes.cart.fullPath),
              ),
              _Stat(
                value: orders,
                label: loc.profile_stat_orders,
                onTap: () => context.push(MyOrderRoutes.myOrder.fullPath),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, required this.onTap});

  /// Null while it loads.
  final int? value;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const ink = AppColors.white;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(SDSpacingConstant.r12),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: SDSpacingConstant.h8),
          child: Column(
            children: [
              Text(
                value?.toString() ?? '–',
                style: SDTextStyle.title(context.palette)
                    .copyWith(color: ink, fontFeatures: SDTextStyle.tabular),
              ),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SDTextStyle.caption(context.palette)
                    .copyWith(color: ink.withValues(alpha: 0.7)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Up to six saved products, newest first; "See all" opens Favorites.
class _FavoritesCard extends StatelessWidget {
  const _FavoritesCard();

  static const double _thumbWidth = 88;
  static const double _thumbHeight =
      _thumbWidth / UIConstants.productImageAspect;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final loc = context.loc;

    return BlocBuilder<FavoritesPreviewController, FavoritesPreviewState>(
      builder: (context, state) {
        final Widget body = switch (state.status) {
          FavoritesPreviewStatus.loading => Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                SDSkeleton(
                  width: _thumbWidth,
                  height: _thumbHeight,
                  radius: UIConstants.imageRadius,
                ),
                SizedBox(width: SDSpacingConstant.w12),
              ],
            ],
          ),
          FavoritesPreviewStatus.error => SectionError(
            onRetry: context.read<FavoritesPreviewController>().load,
          ),
          FavoritesPreviewStatus.loaded when state.products.isEmpty => Text(
            loc.profile_favorites_empty,
            style: SDTextStyle.body(colors).copyWith(color: colors.muted),
          ),
          FavoritesPreviewStatus.loaded => SizedBox(
            height: _thumbHeight + SDSpacingConstant.h24,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: state.products.length,
              separatorBuilder: (_, _) {
                return SizedBox(width: SDSpacingConstant.w12);
              },
              itemBuilder: (context, index) {
                final product = state.products[index];
                return Semantics(
                  button: true,
                  label: product.name,
                  child: GestureDetector(
                    onTap: () => context.push(
                      ProductRoutes.productDetailLocation(product.id),
                    ),
                    child: SizedBox(
                      width: _thumbWidth,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CatalogImage(
                            path: product.imageUrl,
                            width: _thumbWidth,
                            height: _thumbHeight,
                            borderRadius: UIConstants.imageRadius,
                          ),
                          SizedBox(height: SDSpacingConstant.h4),
                          PriceText(
                            price: product.price,
                            style: SDTextStyle.captionStrong(colors),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        };

        return SDCard(
          padding: EdgeInsets.fromLTRB(
            SDSpacingConstant.w16,
            SDSpacingConstant.h8,
            SDSpacingConstant.w16,
            SDSpacingConstant.h16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: state.total > 0
                    ? loc.wishlist_title_count(state.total)
                    : loc.wishlist_title,
                actionLabel: loc.common_see_all,
                onAction: () => context.push(WishlistRoutes.wishlist.fullPath),
              ),
              SizedBox(height: SDSpacingConstant.h4),
              body,
            ],
          ),
        );
      },
    );
  }
}

class _OrdersCard extends StatelessWidget {
  const _OrdersCard({required this.state});

  final ProfileState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final loc = context.loc;
    final shortcuts = [
      (
        OrderStatus.waitingForConfirmation,
        Icons.pending_actions_outlined,
        loc.order_status_to_confirm,
      ),
      (
        OrderStatus.waitingForPickup,
        Icons.inventory_2_outlined,
        loc.order_status_to_ship,
      ),
      (
        OrderStatus.waitingForDelivery,
        Icons.local_shipping_outlined,
        loc.order_status_on_the_way,
      ),
      (
        OrderStatus.delivered,
        Icons.check_circle_outline,
        loc.order_status_delivered,
      ),
    ];

    return SDCard(
      padding: EdgeInsets.fromLTRB(
        SDSpacingConstant.w16,
        SDSpacingConstant.h8,
        SDSpacingConstant.w16,
        SDSpacingConstant.h12,
      ),
      child: Column(
        children: [
          SectionHeader(
            title: loc.orders_title,
            actionLabel: loc.common_see_all,
            onAction: () => context.push(MyOrderRoutes.myOrder.fullPath),
          ),
          if (state.countsStatus == ProfileSectionStatus.error)
            SectionError(onRetry: context.read<ProfileController>().loadCounts)
          else
            Row(
              children: [
                for (final (status, icon, label) in shortcuts)
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(
                        SDSpacingConstant.r12,
                      ),
                      onTap: () => context.push(
                        Uri(
                          path: MyOrderRoutes.myOrder.fullPath,
                          queryParameters: {
                            'status': '${OrderStatusExt.tabs.indexOf(status)}',
                          },
                        ).toString(),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: SDSpacingConstant.h8,
                        ),
                        child: Column(
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Icon(icon, color: colors.ink),
                                if ((state.counts[status] ?? 0) > 0)
                                  Positioned(
                                    right: -SDSpacingConstant.w12,
                                    top: -SDSpacingConstant.h6,
                                    child: SDCountBadge(
                                      count: state.counts[status]!,
                                    ),
                                  ),
                              ],
                            ),
                            SizedBox(height: SDSpacingConstant.h8),
                            Text(
                              label,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SDTextStyle.caption(colors),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SDCard(
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SDDivider(),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
    this.trailing,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final String? value;
  final Widget? trailing;
  final bool danger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette colors = context.palette;
    final String? text = value;

    return SDRow(
      label: label,
      emphasized: true,
      leading: SDIcon(icon, color: danger ? colors.danger : colors.muted),
      onTap: onTap,
      trailing: danger
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (text != null)
                  Text(text, style: SDTextStyle.caption(colors)),
                ?trailing,
                SizedBox(width: SDSpacingConstant.w4),
                const SDIcon(SDGlyph.chevron, size: SDIconSize.small),
              ],
            ),
    );
  }
}
