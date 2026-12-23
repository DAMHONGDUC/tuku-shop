import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/order/domain/domain.dart';

import 'order_status_text.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order, required this.onTap});

  final OrderEntity order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final first = order.items.first;
    final more = order.items.length - 1;
    final locale = Localizations.localeOf(context).toLanguageTag();

    return SDCard(
      onTap: onTap,
      padding: EdgeInsets.all(SDSpacingConstant.r16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('#${order.id}', style: SDTextStyle.bodyStrong(colors)),
              SizedBox(width: SDSpacingConstant.w8),
              Text(
                DateFormat.yMMMd(locale).format(order.createdAt),
                style: SDTextStyle.caption(colors),
              ),
              const Spacer(),
              TagChip(
                label: order.status.label(context),
                color: order.status.tone(context),
              ),
            ],
          ),
          SizedBox(height: SDSpacingConstant.h12),
          Row(
            children: [
              CatalogImage(
                path: first.imageUrl,
                width: 56,
                height: 70,
                borderRadius: SDSpacingConstant.r8,
              ),
              SizedBox(width: SDSpacingConstant.w12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      first.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SDTextStyle.body(colors),
                    ),
                    Text(
                      more > 0
                          ? context.loc.order_more_items(more)
                          : '${first.colorName} · ${first.size} · ×${first.quantity}',
                      style: SDTextStyle.caption(colors),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: SDSpacingConstant.h12),
          Row(
            children: [
              Text(
                context.loc.order_items_total(order.itemCount),
                style: SDTextStyle.caption(colors),
              ),
              const Spacer(),
              PriceText(
                price: order.total,
                style: SDTextStyle.bodyStrong(colors),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
