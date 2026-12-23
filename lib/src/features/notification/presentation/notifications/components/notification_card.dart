import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/notification/domain/domain.dart';

/// One notification: a tinted type icon, the message, its age and an unread
/// dot.
class NotificationCard extends StatelessWidget {
  final NotificationEntity notification;
  final VoidCallback? onTap;

  const NotificationCard({super.key, required this.notification, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final isUnread = !notification.isRead;
    final tint = _tint(context, notification.type);

    return SDCard(
      color: isUnread ? colors.accentSoft : null,
      onTap: onTap,
      padding: EdgeInsets.all(SDSpacingConstant.r16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: SDSpacingConstant.w44,
            height: SDSpacingConstant.h44,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: SDIcon(notification.type.iconData, color: tint),
            ),
          ),
          SizedBox(width: SDSpacingConstant.w12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SDTextStyle.bodyStrong(colors),
                      ),
                    ),
                    SizedBox(width: SDSpacingConstant.w8),
                    Text(
                      _age(context, notification.timestamp),
                      style: SDTextStyle.caption(colors),
                    ),
                  ],
                ),
                SizedBox(height: SDSpacingConstant.h4),
                Text(
                  notification.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: SDTextStyle.caption(colors),
                ),
              ],
            ),
          ),
          if (isUnread) ...[
            SizedBox(width: SDSpacingConstant.w8),
            Padding(
              padding: EdgeInsets.only(top: SDSpacingConstant.h4),
              child: Container(
                width: SDSpacingConstant.w8,
                height: SDSpacingConstant.h8,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  static Color _tint(BuildContext context, NotificationType type) {
    final colors = context.palette;
    return switch (type) {
      NotificationType.orderUpdate => colors.primary,
      NotificationType.promotion => colors.danger,
      NotificationType.newProduct => colors.warning,
      NotificationType.account || NotificationType.general => colors.success,
    };
  }

  static String _age(BuildContext context, DateTime time) {
    final diff = DateTime.now().difference(time);
    final loc = context.loc;
    if (diff.inHours < 1) return loc.notifications_minutes_ago(diff.inMinutes);
    if (diff.inDays < 1) return loc.notifications_hours_ago(diff.inHours);
    return loc.notifications_days_ago(diff.inDays);
  }
}
