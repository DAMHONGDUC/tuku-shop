import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';

/// A section's title with a "See all" link at its far end when [onAction] is set.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final String? label = actionLabel;

    return SDSectionHeader(
      title,
      action: label == null || onAction == null
          ? null
          : InkWell(
              onTap: onAction,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: SDDimension.touchTarget),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      label,
                      style: SDTextStyle.captionStrong(context.sdTheme),
                    ),
                    const SDIcon(SDGlyph.chevron, size: SDIconSize.small),
                  ],
                ),
              ),
            ),
    );
  }
}
