import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// An empty state alone in the middle of the screen, still scrollable so pull-to-refresh works.
class EmptyScrollView extends StatelessWidget {
  const EmptyScrollView({super.key, required this.empty});

  final SDEmptyState empty;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: <Widget>[SDEmptyFill(empty: empty)],
    );
  }
}
