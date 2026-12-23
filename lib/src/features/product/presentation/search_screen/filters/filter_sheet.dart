import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/product/domain/domain.dart';
import 'package:tuku_shop/src/features/product/presentation/category_products/sort_chips.dart';

import 'search_filters_controller.dart';

/// A group of options in [FilterSheet]; a quick chip opens one alone.
enum FilterSection { sort, category, price, rating, size, color, more }

/// Ways to narrow search results, edited as a draft and applied with
/// "Show results"; "Reset" clears the sections on show and applies at
/// once. Shows every [FilterSection] by default, or only the
/// given ones (a quick chip's small sheet, sized to its content). Returns
/// the new filters and sort, or null if dismissed.
class FilterSheet extends StatefulWidget {
  const FilterSheet({
    super.key,
    required this.filters,
    required this.sort,
    this.sections = FilterSection.values,
  });

  final ProductFilters filters;
  final ProductSort sort;
  final List<FilterSection> sections;

  /// Ratings offered as "x★ & up".
  static const ratingSteps = [4.5, 4.0];

  static String title(BuildContext context, FilterSection section) {
    final loc = context.loc;
    return switch (section) {
      FilterSection.sort => loc.filter_sort,
      FilterSection.category => loc.filter_category,
      FilterSection.price => loc.filter_price,
      FilterSection.rating => loc.filter_rating,
      FilterSection.size => loc.filter_size,
      FilterSection.color => loc.filter_color,
      FilterSection.more => loc.filter_more,
    };
  }

  static Future<(ProductFilters, ProductSort)?> show(
    BuildContext context, {
    required ProductFilters filters,
    required ProductSort sort,
    List<FilterSection> sections = FilterSection.values,
  }) {
    return showSDSheet<(ProductFilters, ProductSort)>(
      context,
      sheet: BlocProvider.value(
        value: context.read<SearchFiltersController>(),
        child: FilterSheet(filters: filters, sort: sort, sections: sections),
      ),
    );
  }

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late ProductSort _sort = widget.sort;
  late String? _categoryId = widget.filters.categoryId;
  late ProductTag? _tag = widget.filters.tag;
  late bool _onSale = widget.filters.onSaleOnly;
  late bool _inStock = widget.filters.inStockOnly;
  late double? _minPrice = widget.filters.minPrice;
  late double? _maxPrice = widget.filters.maxPrice;
  late final Set<String> _sizes = {...widget.filters.sizes};
  late final Set<String> _colors = {...widget.filters.colors};
  late double? _minRating = widget.filters.minRating;

  /// One section alone: titled by it, as tall as its options.
  bool get _single => widget.sections.length == 1;

  /// Clears only the sections on show, then applies at once.
  void _reset() {
    for (final section in widget.sections) {
      switch (section) {
        case FilterSection.sort:
          _sort = ProductSort.recommended;
        case FilterSection.category:
          _categoryId = null;
        case FilterSection.price:
          _minPrice = null;
          _maxPrice = null;
        case FilterSection.rating:
          _minRating = null;
        case FilterSection.size:
          _sizes.clear();
        case FilterSection.color:
          _colors.clear();
        case FilterSection.more:
          _onSale = false;
          _inStock = false;
          _tag = null;
      }
    }
    _apply();
  }

  void _apply() {
    Navigator.of(context).pop((
      ProductFilters(
        categoryId: _categoryId,
        tag: _tag,
        onSaleOnly: _onSale,
        inStockOnly: _inStock,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        sizes: {..._sizes},
        colors: {..._colors},
        minRating: _minRating,
      ),
      _sort,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final body = BlocBuilder<SearchFiltersController, SearchFiltersState>(
      builder: (context, state) {
        return switch (state.status) {
          SearchFiltersStatus.loading => ListView(
            shrinkWrap: _single,
            padding: EdgeInsets.zero,
            children: [
              for (var i = 0; i < (_single ? 1 : 5); i++) ...[
                SDSkeleton(width: 120, height: SDSpacingConstant.h16),
                SizedBox(height: SDSpacingConstant.h12),
                SDSkeleton(height: SDDimension.touchTarget),
                SizedBox(height: SDSpacingConstant.h24),
              ],
            ],
          ),
          SearchFiltersStatus.error => Padding(
            padding: EdgeInsets.all(SDSpacingConstant.r16),
            child: SectionError(
              onRetry: context.read<SearchFiltersController>().load,
            ),
          ),
          SearchFiltersStatus.loaded => _options(state),
        };
      },
    );

    return SDSheet(
      title: _single
          ? FilterSheet.title(context, widget.sections.single)
          : loc.filter_title,
      closeLabel: MaterialLocalizations.of(context).closeButtonTooltip,
      heightFactor: _single ? null : SDSheet.maxHeightFactor,
      child: Column(
        mainAxisSize: _single ? MainAxisSize.min : MainAxisSize.max,
        children: <Widget>[
          if (_single) Flexible(child: body) else Expanded(child: body),
          SDBottomActions(
            inset: false,
            actions: <Widget>[
              SDButton(
                label: loc.filter_reset,
                onPressed: _reset,
                variant: SDButtonVariant.secondary,
              ),
              SDButton(label: loc.filter_apply, onPressed: _apply),
            ],
          ),
        ],
      ),
    );
  }

  Widget _options(SearchFiltersState state) {
    return ListView(
      shrinkWrap: _single,
      padding: EdgeInsets.zero,
      children: [
        for (final section in widget.sections) _section(section, state),
      ],
    );
  }

  Widget _section(FilterSection section, SearchFiltersState state) {
    final loc = context.loc;
    final facets = state.facets!;
    // A single section is already named by the sheet title.
    final title = _single ? null : FilterSheet.title(context, section);

    switch (section) {
      case FilterSection.sort:
        return _Group(
          title: title,
          child: _chips([
            for (final option in ProductSort.values)
              SDChoiceChip(
                label: SortChips.label(context, option),
                selected: _sort == option,
                onTap: () => setState(() => _sort = option),
              ),
          ]),
        );
      case FilterSection.category:
        return _Group(
          title: title,
          child: _chips([
            SDChoiceChip(
              label: loc.filter_all,
              selected: _categoryId == null,
              onTap: () => setState(() => _categoryId = null),
            ),
            for (final category in state.categories)
              SDChoiceChip(
                label: category.name,
                selected: _categoryId == category.id,
                onTap: () => setState(() => _categoryId = category.id),
              ),
          ]),
        );
      case FilterSection.price:
        final low = _minPrice ?? facets.minPrice;
        final high = _maxPrice ?? facets.maxPrice;
        return _Group(
          title: title,
          trailing: '${AppFormat.price(low)} – ${AppFormat.price(high)}',
          child: RangeSlider(
            min: facets.minPrice,
            max: facets.maxPrice,
            divisions: ((facets.maxPrice - facets.minPrice) / 5).ceil().clamp(
              1,
              1000,
            ),
            values: RangeValues(low, high),
            labels: RangeLabels(AppFormat.price(low), AppFormat.price(high)),
            onChanged: (range) => setState(() {
              // The full range is "no price filter".
              _minPrice = range.start <= facets.minPrice ? null : range.start;
              _maxPrice = range.end >= facets.maxPrice ? null : range.end;
            }),
          ),
        );
      case FilterSection.rating:
        return _Group(
          title: title,
          child: _chips([
            SDChoiceChip(
              label: loc.filter_any,
              selected: _minRating == null,
              onTap: () => setState(() => _minRating = null),
            ),
            for (final step in FilterSheet.ratingSteps)
              SDChoiceChip(
                label: loc.filter_rating_up(step.toStringAsFixed(1)),
                selected: _minRating == step,
                onTap: () => setState(() => _minRating = step),
              ),
          ]),
        );
      case FilterSection.size:
        return _Group(
          title: title,
          child: _chips([
            for (final size in facets.sizes)
              SDChoiceChip(
                label: size,
                selected: _sizes.contains(size),
                onTap: () => setState(
                  () => _sizes.contains(size)
                      ? _sizes.remove(size)
                      : _sizes.add(size),
                ),
              ),
          ]),
        );
      case FilterSection.color:
        return _Group(
          title: title,
          child: _chips([
            for (final color in facets.colors)
              _ColorChip(
                color: color,
                selected: _colors.contains(color.name),
                onTap: () => setState(
                  () => _colors.contains(color.name)
                      ? _colors.remove(color.name)
                      : _colors.add(color.name),
                ),
              ),
          ]),
        );
      case FilterSection.more:
        return _Group(
          title: title,
          child: _chips([
            SDChoiceChip(
              label: loc.filter_on_sale,
              selected: _onSale,
              leading: SDIcon(
                Icons.local_offer_outlined,
                size: SDIconSize.small,
              ),
              onTap: () => setState(() => _onSale = !_onSale),
            ),
            SDChoiceChip(
              label: loc.filter_in_stock,
              selected: _inStock,
              leading: SDIcon(
                Icons.inventory_2_outlined,
                size: SDIconSize.small,
              ),
              onTap: () => setState(() => _inStock = !_inStock),
            ),
            SDChoiceChip(
              label: loc.filter_new,
              selected: _tag == ProductTag.newArrival,
              onTap: () => setState(
                () => _tag = _tag == ProductTag.newArrival
                    ? null
                    : ProductTag.newArrival,
              ),
            ),
            SDChoiceChip(
              label: loc.filter_best_sellers,
              selected: _tag == ProductTag.bestSeller,
              onTap: () => setState(
                () => _tag = _tag == ProductTag.bestSeller
                    ? null
                    : ProductTag.bestSeller,
              ),
            ),
          ]),
        );
    }
  }

  Widget _chips(List<Widget> chips) {
    return Wrap(
      spacing: SDSpacingConstant.w8,
      runSpacing: SDSpacingConstant.h8,
      children: chips,
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.child, this.trailing});

  /// Null drops the heading; [trailing] still shows.
  final String? title;
  final String? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;

    return Padding(
      padding: EdgeInsets.only(bottom: SDSpacingConstant.h24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null || trailing != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    title ?? '',
                    style: SDTextStyle.bodyStrong(colors),
                  ),
                ),
                if (trailing != null)
                  Text(
                    trailing!,
                    style: SDTextStyle.body(colors).copyWith(
                      color: colors.primary,
                      fontFeatures: SDTextStyle.tabular,
                    ),
                  ),
              ],
            ),
            SizedBox(height: SDSpacingConstant.h12),
          ],
          child,
        ],
      ),
    );
  }
}

/// A colour name with its swatch.
class _ColorChip extends StatelessWidget {
  const _ColorChip({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final FacetColor color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SDChoiceChip(
      label: color.name,
      selected: selected,
      onTap: onTap,
      leading: Container(
        width: SDSpacingConstant.r16,
        height: SDSpacingConstant.r16,
        decoration: BoxDecoration(
          color: AppFormat.color(color.hex),
          shape: BoxShape.circle,
          border: Border.all(color: context.palette.line),
        ),
      ),
    );
  }
}
