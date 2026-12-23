import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/category/presentation/categories_section/categories_section_controller.dart';
import 'package:tuku_shop/src/features/category/presentation/widgets/category_card.dart';

/// The Categories tab: every category as a color-coded card.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<CategoriesController>()..getData(),
      child: const _View(),
    );
  }
}

class _View extends StatelessWidget {
  const _View();

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final controller = context.read<CategoriesController>();
    final double spacing = SDSpacingConstant.r12;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppTopBar(title: context.loc.categories_title, large: true),
      body: SafeArea(
        bottom: false,
        child: SDRefreshIndicator(
          onRefresh: () async => controller.getData(),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  SDDimension.gutter,
                  SDSpacingConstant.h8,
                  SDDimension.gutter,
                  SDDimension.navClearance(context),
                ),
                sliver: BlocBuilder<CategoriesController, CategoriesState>(
                  builder: (context, state) {
                    final SliverGridDelegate delegate =
                        SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: spacing,
                          crossAxisSpacing: spacing,
                          mainAxisExtent: 112,
                        );
                    if (state is CategoriesError) {
                      return SliverToBoxAdapter(
                        child: SectionError(onRetry: controller.getData),
                      );
                    }
                    if (state is CategoriesLoaded) {
                      return SliverGrid.builder(
                        gridDelegate: delegate,
                        itemCount: state.categories.length,
                        itemBuilder: (context, index) {
                          return CategoryGridCard(
                            category: state.categories[index],
                          );
                        },
                      );
                    }
                    return SliverGrid.builder(
                      gridDelegate: delegate,
                      itemCount: 8,
                      itemBuilder: (_, _) {
                        return SDSkeleton(
                          height: 112,
                          radius: UIConstants.cardRadius,
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
