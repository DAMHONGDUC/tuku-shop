import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// The round back button, for a bar that is not an [AppTopBar], such as one over a photo.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  /// The bar's `leadingWidth`, so the button lines up with [AppTopBar]'s.
  static double get slotWidth =>
      SDSpacingConstant.w16 + SDDimension.touchTarget;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: SDRoundButton(
        icon: SDGlyph.back,
        label: MaterialLocalizations.of(context).backButtonTooltip,
        onTap: () => Navigator.of(context).maybePop(),
      ),
    );
  }
}
