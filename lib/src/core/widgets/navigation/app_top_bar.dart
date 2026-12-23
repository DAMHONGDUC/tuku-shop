import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

import 'cart_action_button.dart';

/// The app bar of every screen: the kit's header with the cart button last, unless [showCart] is off.
///
/// [large] is for tab roots, which have no back button.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    this.title = '',
    this.subtitle,
    this.onTitle,
    this.actions = const <Widget>[],
    this.showCart = true,
    this.large = false,
    this.bottom,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onTitle;
  final List<Widget> actions;
  final bool showCart;
  final bool large;
  final PreferredSizeWidget? bottom;

  SDHeaderBar _header({String? leadingLabel, VoidCallback? onLeading}) {
    return SDHeaderBar(
      title: title,
      subtitle: subtitle,
      onTitle: onTitle,
      large: large,
      leadingLabel: leadingLabel,
      onLeading: onLeading,
      actions: <Widget>[...actions, if (showCart) const CartActionButton()],
      bottom: bottom,
    );
  }

  @override
  Size get preferredSize => _header().preferredSize;

  @override
  Widget build(BuildContext context) {
    return _header(
      leadingLabel: MaterialLocalizations.of(context).backButtonTooltip,
      onLeading: large ? null : () => Navigator.of(context).maybePop(),
    );
  }
}
