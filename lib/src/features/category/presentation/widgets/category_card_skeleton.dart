import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';

/// Placeholder for [CategoryCard]: the round photo and a short name line.
class CategoryCardSkeleton extends StatelessWidget {
  const CategoryCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: UIConstants.categoriesCardWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SDSkeleton(
            width: UIConstants.categoriesImageWidth,
            height: UIConstants.categoriesImageHeight,
            radius: UIConstants.categoriesImageWidth / 2,
          ),
          SizedBox(height: SDSpacingConstant.h8),
          SDSkeleton(width: 48, height: SDSpacingConstant.h10),
        ],
      ),
    );
  }
}
