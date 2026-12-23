import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';

/// The search pill, filter and cart on one row; snaps back into view on
/// scroll up. The pill is the same [SDSearchField] the Search screen edits.
class HomeSliverAppBar extends StatelessWidget {
  const HomeSliverAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return SliverAppBar(
      floating: true,
      snap: true,
      backgroundColor: colors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: SDSpacingConstant.h64,
      titleSpacing: SDDimension.gutter,
      actionsPadding: EdgeInsets.only(right: SDSpacingConstant.w16),
      actions: [
        FilterActionButton(
          onTap: () => context.push(HomeRoutes.searchLocation(filters: true)),
        ),
        const CartActionButton(),
      ],
      title: const _SearchPill(),
    );
  }
}

/// Looks like the Search screen's field, and opens it.
class _SearchPill extends StatefulWidget {
  const _SearchPill();

  @override
  State<_SearchPill> createState() => _SearchPillState();
}

class _SearchPillState extends State<_SearchPill> {
  final TextEditingController _empty = TextEditingController();

  @override
  void dispose() {
    _empty.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String hint = context.loc.home_search_hint;

    return SDPressableScale(
      label: hint,
      onTap: () => context.push(HomeRoutes.searchLocation()),
      child: AbsorbPointer(
        child: SDSearchField(controller: _empty, hint: hint, clearLabel: ''),
      ),
    );
  }
}
