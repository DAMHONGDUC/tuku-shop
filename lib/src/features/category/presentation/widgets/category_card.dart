import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/category/domain/domain.dart';

/// A category opens Search narrowed to it, so the shopper can keep
/// filtering or type to search inside it.
void openCategory(BuildContext context, CategoryEntity category) {
  context.push(HomeRoutes.searchLocation(categoryId: category.id));
}

/// Round photo and name, for the Home strip.
class CategoryCard extends StatelessWidget {
  final CategoryEntity category;

  const CategoryCard({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return SDPressableScale(
      label: category.name,
      onTap: () => openCategory(context, category),
      child: SizedBox(
        width: UIConstants.categoriesCardWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: UIConstants.categoriesImageWidth,
              height: UIConstants.categoriesImageHeight,
              padding: EdgeInsets.all(SDSpacingConstant.r3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: context.palette.line),
              ),
              child: ClipOval(
                child: ColoredBox(
                  color: context.palette.chip,
                  child: CatalogImage(path: category.imageUrl),
                ),
              ),
            ),
            SizedBox(height: SDSpacingConstant.h8),
            Text(
              category.name,
              style: SDTextStyle.caption(context.palette)
                  .copyWith(color: context.palette.ink),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// A neutral card with a product photo and a serif name, for the
/// Categories tab.
class CategoryGridCard extends StatelessWidget {
  final CategoryEntity category;

  const CategoryGridCard({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return SDCard(
      color: colors.chip,
      onTap: () => openCategory(context, category),
      child: Stack(
        children: [
          Positioned(
            right: -SDSpacingConstant.w8,
            bottom: -SDSpacingConstant.h8,
            width: 84,
            height: 104,
            child: CatalogImage(
              path: category.imageUrl,
              borderRadius: UIConstants.imageRadius,
            ),
          ),
          Padding(
            padding: EdgeInsets.all(SDSpacingConstant.r12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 96,
                  child: Text(
                    category.name,
                    maxLines: 2,
                    style: SDTextStyle.bodyStrong(colors),
                  ),
                ),
                const Spacer(),
                Text(
                  context.loc.common_items_count(category.numOfProduct),
                  style: SDTextStyle.caption(colors),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
