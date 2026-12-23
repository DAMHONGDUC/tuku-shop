import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// Room for a pinned row that is more than buttons (a total, round icons), placed like [SDBottomActions].
class BottomDock extends StatelessWidget {
  const BottomDock({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          SDDimension.gutter,
          SDSpacingConstant.h8,
          SDDimension.gutter,
          SDDimension.bottomEdge,
        ),
        child: child,
      ),
    );
  }
}
