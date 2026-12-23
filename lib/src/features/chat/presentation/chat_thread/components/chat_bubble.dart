import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/chat/domain/domain.dart';

/// One message: the customer's on the right in brand purple, the other
/// side's on the left on a card, each with its time.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message});

  final ChatMessage message;

  static String time(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final mine = message.isMine;
    final Radius corner = Radius.circular(SDSpacingConstant.r16);
    final Radius tail = Radius.circular(SDSpacingConstant.r4);

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Column(
          crossAxisAlignment: mine
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: SDSpacingConstant.w12,
                vertical: SDSpacingConstant.h10,
              ),
              decoration: BoxDecoration(
                color: mine ? colors.primary : colors.chip,
                borderRadius: BorderRadius.only(
                  topLeft: corner,
                  topRight: corner,
                  bottomLeft: mine ? corner : tail,
                  bottomRight: mine ? tail : corner,
                ),
              ),
              child: Text(
                message.text,
                style: SDTextStyle.body(colors).copyWith(
                  color: mine ? colors.onPrimary : colors.ink,
                  height: 1.4,
                ),
              ),
            ),
            SizedBox(height: SDSpacingConstant.h2),
            Text(time(message.sentAt), style: SDTextStyle.note(colors)),
          ],
        ),
      ),
    );
  }
}
