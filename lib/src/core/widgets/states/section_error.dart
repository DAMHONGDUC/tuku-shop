import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/l10n/l10n.dart';

/// A failed section: what went wrong and a Retry, without blocking the rest of the screen.
class SectionError extends StatelessWidget {
  const SectionError({super.key, required this.onRetry, this.message});

  final VoidCallback onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return SDBanner(
      kind: SDBannerKind.warning,
      message: message ?? context.loc.common_load_failed,
      action: SDButton(
        label: context.loc.common_retry,
        size: SDButtonSize.small,
        variant: SDButtonVariant.secondary,
        onPressed: onRetry,
      ),
    );
  }
}
