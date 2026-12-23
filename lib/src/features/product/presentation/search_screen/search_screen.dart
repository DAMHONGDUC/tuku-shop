import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/product/domain/domain.dart';
import 'package:tuku_shop/src/features/product/presentation/product_list/product_grid_section.dart';
import 'package:tuku_shop/src/features/product/presentation/product_list/product_list_controller.dart';
import 'package:tuku_shop/src/features/product/presentation/product_list/product_strip_section.dart';

import 'filters/filter_sheet.dart';
import 'filters/quick_filter_chips.dart';
import 'filters/search_filters_controller.dart';
import 'search_suggestions_controller.dart';

/// Search that is never blank: recent, trending and recommended items
/// before typing, live paged results after. Filters narrow the results and
/// work without a keyword too.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key, this.openFilters = false, this.categoryId});

  /// Opens the filter sheet on arrival (Home's filter button).
  final bool openFilters;

  /// Starts narrowed to this category (a category card).
  final String? categoryId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<SearchSuggestionsController>()..load(),
        ),
        BlocProvider(
          create: (_) {
            final results = getIt<ProductListController>();
            if (categoryId != null) {
              results.applyFilters(
                ProductFilters(categoryId: categoryId),
                ProductSort.recommended,
              );
            }
            return results;
          },
        ),
        BlocProvider(create: (_) => getIt<SearchFiltersController>()..load()),
      ],
      child: _SearchView(
        openFilters: openFilters,
        // Arriving from a category means browsing, not typing.
        autofocus: !openFilters && categoryId == null,
      ),
    );
  }
}

class _SearchView extends StatefulWidget {
  const _SearchView({required this.openFilters, required this.autofocus});

  final bool openFilters;
  final bool autofocus;

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> {
  final _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.openFilters) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openFilters();
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _search(String keyword, {bool save = false}) {
    context.read<ProductListController>().search(keyword);
    if (save) context.read<SearchSuggestionsController>().save(keyword);
  }

  void _useSuggestion(String keyword) {
    _textController.text = keyword;
    _textController.selection = TextSelection.collapsed(offset: keyword.length);
    FocusScope.of(context).unfocus();
    _search(keyword, save: true);
  }

  /// Every section by default; a quick chip passes just its own.
  Future<void> _openFilters([
    List<FilterSection> sections = FilterSection.values,
  ]) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final results = context.read<ProductListController>();
    final picked = await FilterSheet.show(
      context,
      filters: results.state.query.filters,
      sort: results.state.query.sort,
      sections: sections,
    );
    // Closing the sheet hands focus back to the search field; the shopper
    // is looking at results now, so keep the keyboard down.
    FocusManager.instance.primaryFocus?.unfocus();
    if (picked == null) return;
    results.applyFilters(picked.$1, picked.$2);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final results = context.read<ProductListController>();

    return SDKeyboardDismiss(
      child: BlocBuilder<ProductListController, ProductListState>(
        buildWhen: (a, b) => a.query != b.query,
        builder: (context, state) {
          final query = state.query;
          final showResults =
              query.keyword.isNotEmpty || !query.filters.isEmpty;

          return Scaffold(
            backgroundColor: colors.background,
            appBar: AppBar(
              backgroundColor: colors.background,
              surfaceTintColor: Colors.transparent,
              titleSpacing: 0,
              leadingWidth: AppBackButton.slotWidth,
              leading: const AppBackButton(),
              actionsPadding: EdgeInsets.only(right: SDSpacingConstant.w16),
              actions: [
                FilterActionButton(
                  onTap: _openFilters,
                  activeCount: query.filters.activeCount,
                ),
                const CartActionButton(),
              ],
              bottom: PreferredSize(
                preferredSize: Size.fromHeight(QuickFilterChips.height),
                child: QuickFilterChips(
                  onOpen: (section) => _openFilters([section]),
                ),
              ),
              title: SDSearchField(
                controller: _textController,
                hint: context.loc.search_hint,
                clearLabel: context.loc.search_clear,
                autofocus: widget.autofocus,
                onChanged: _search,
                onSubmitted: (value) => _search(value, save: true),
              ),
            ),
            body: showResults
                ? LoadMoreListener(
                    onLoadMore: results.loadMore,
                    child: CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.symmetric(
                            horizontal: SDDimension.gutter,
                            vertical: SDSpacingConstant.h16,
                          ),
                          sliver: ProductGridSection.sliver(
                            emptyTitle: context.loc.search_no_results_title,
                            emptyMessage: context.loc.search_no_results_message,
                          ),
                        ),
                      ],
                    ),
                  )
                : _Suggestions(onPick: _useSuggestion),
          );
        },
      ),
    );
  }
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final headingStyle = SDTextStyle.bodyStrong(colors);

    return BlocBuilder<SearchSuggestionsController, SearchSuggestionsState>(
      builder: (context, state) {
        return ListView(
          padding: EdgeInsets.symmetric(
            horizontal: SDDimension.gutter,
            vertical: SDSpacingConstant.h16,
          ),
          children: [
            if (state.recent.isNotEmpty) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(context.loc.search_recent, style: headingStyle),
                  SDButton(
                    label: context.loc.search_clear,
                    size: SDButtonSize.small,
                    variant: SDButtonVariant.secondary,
                    onPressed: () => context
                        .read<SearchSuggestionsController>()
                        .clearRecent(),
                  ),
                ],
              ),
              _ChipWrap(items: state.recent, onPick: onPick),
              SizedBox(height: SDSpacingConstant.h24),
            ],
            Text(context.loc.search_trending, style: headingStyle),
            SizedBox(height: SDSpacingConstant.h12),
            if (state.isLoading)
              SDSkeleton(height: SDDimension.touchTarget, width: 240)
            else
              _ChipWrap(
                items: state.trending,
                onPick: onPick,
                icon: Icons.trending_up_rounded,
              ),
            SizedBox(height: SDSpacingConstant.h24),
            Text(context.loc.search_recommended, style: headingStyle),
            SizedBox(height: SDSpacingConstant.h12),
            BlocProvider(
              create: (_) => getIt<ProductListController>()
                ..load(
                  const ProductQuery(tag: ProductTag.bestSeller, pageSize: 8),
                ),
              child: const ProductStripSection(),
            ),
          ],
        );
      },
    );
  }
}

class _ChipWrap extends StatelessWidget {
  const _ChipWrap({required this.items, required this.onPick, this.icon});

  final List<String> items;
  final ValueChanged<String> onPick;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: SDSpacingConstant.w8,
      runSpacing: SDSpacingConstant.h8,
      children: [
        for (final item in items)
          SDChoiceChip(
            label: item,
            selected: false,
            leading: switch (icon) {
              final IconData mark => SDIcon(mark, size: SDIconSize.small),
              null => null,
            },
            onTap: () => onPick(item),
          ),
      ],
    );
  }
}
