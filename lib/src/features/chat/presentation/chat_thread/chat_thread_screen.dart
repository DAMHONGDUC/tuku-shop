import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:system_design/system_design.dart';
import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/di/injector.dart';
import 'package:tuku_shop/src/features/seller/domain/domain.dart';

import '../widgets/chat_peer_avatar.dart';
import 'chat_thread_controller.dart';
import 'components/chat_bubble.dart';
import 'components/chat_composer.dart';
import 'components/typing_bubble.dart';

/// One thread with a shop or Tuku Care: messages, quick questions that fit
/// who you talk to, and a composer.
class ChatThreadScreen extends StatelessWidget {
  const ChatThreadScreen({super.key, required this.peerId});

  /// A seller id, or [ChatRoutes.supportPeerId].
  final String peerId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ChatThreadController>()..open(peerId),
      child: _View(peerId: peerId),
    );
  }
}

class _View extends StatelessWidget {
  const _View({required this.peerId});

  final String peerId;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    final loc = context.loc;

    return BlocConsumer<ChatThreadController, ChatThreadState>(
      listenWhen: (a, b) => b.failureCount > a.failureCount,
      listener: (context, _) => SDNotice(
        message: loc.support_send_failed,
        kind: SDNoticeKind.error,
      ).show(context),
      builder: (context, state) {
        final controller = context.read<ChatThreadController>();
        final support = peerId == ChatRoutes.supportPeerId;
        final quick = support
            ? [
                loc.support_quick_order,
                loc.support_quick_return,
                loc.support_quick_voucher,
              ]
            : [
                loc.chat_quick_stock,
                loc.chat_quick_size,
                loc.chat_quick_ship,
                loc.chat_quick_discount,
              ];

        return SDKeyboardDismiss(
          child: Scaffold(
            backgroundColor: colors.background,
            appBar: _header(context, state, support),
            body: Column(
              children: [
                Expanded(
                  child: switch (state.status) {
                    ChatThreadStatus.loading => const _Skeleton(),
                    ChatThreadStatus.error => Padding(
                      padding: EdgeInsets.all(SDSpacingConstant.r16),
                      child: SectionError(
                        onRetry: () => controller.open(peerId),
                      ),
                    ),
                    ChatThreadStatus.loaded => _Messages(state: state),
                  },
                ),
                ChatComposer(
                  quickQuestions: quick,
                  enabled: state.status == ChatThreadStatus.loaded,
                  isSending: state.isSending,
                  onSend: controller.send,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Who you talk to; a shop's picture opens its listings.
  AppTopBar _header(BuildContext context, ChatThreadState state, bool support) {
    final Seller? seller = state.seller;
    final Widget avatar = ChatPeerAvatar(
      seller: support ? null : seller,
      size: SDSpacingConstant.r36,
    );

    return AppTopBar(
      title: support ? context.loc.chat_support_name : seller?.name ?? '',
      subtitle: switch (seller) {
        _ when support => context.loc.support_subtitle,
        null => null,
        final Seller shop => context.loc.chat_seller_stats(
          shop.rating.toStringAsFixed(1),
          shop.responseRate,
          AppFormat.compactCount(shop.followerCount),
        ),
      },
      showCart: false,
      actions: <Widget>[
        if (support)
          avatar
        else if (seller != null)
          SDPressableScale(
            label: context.loc.pdp_view_shop,
            onTap: () => context.push(ShopRoutes.shopLocation(seller.id)),
            child: SizedBox.square(
              dimension: SDDimension.touchTarget,
              child: Center(child: avatar),
            ),
          ),
      ],
    );
  }
}

/// Newest at the bottom; the list starts there and grows upward.
class _Messages extends StatelessWidget {
  const _Messages({required this.state});

  final ChatThreadState state;

  @override
  Widget build(BuildContext context) {
    final messages = state.messages.reversed.toList();
    final extra = state.peerTyping ? 1 : 0;

    return ListView.builder(
      reverse: true,
      padding: EdgeInsets.fromLTRB(
        SDDimension.gutter,
        SDSpacingConstant.h16,
        SDDimension.gutter,
        SDSpacingConstant.h8,
      ),
      itemCount: messages.length + extra,
      itemBuilder: (context, index) {
        if (index < extra) return const TypingBubble();
        final message = messages[index - extra];
        // Spacing tightens between consecutive messages from one side.
        final older = index - extra + 1 < messages.length
            ? messages[index - extra + 1]
            : null;
        final sameSide = older != null && older.sender == message.sender;
        return Padding(
          padding: EdgeInsets.only(
            top: sameSide ? SDSpacingConstant.h4 : SDSpacingConstant.h12,
          ),
          child: ChatBubble(message: message),
        );
      },
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  /// Bubble widths, varied like a real conversation.
  static const _widths = [0.7, 0.5, 0.8, 0.45, 0.6];

  @override
  Widget build(BuildContext context) {
    // Five bubbles from the top, all on the start side.
    return ListView(
      padding: EdgeInsets.symmetric(
        horizontal: SDDimension.gutter,
        vertical: SDSpacingConstant.h16,
      ),
      children: [
        for (final w in _widths) ...[
          FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: w,
            child: SDSkeleton(
              height: SDSpacingConstant.h44,
              radius: SDSpacingConstant.r16,
            ),
          ),
          SizedBox(height: SDSpacingConstant.h12),
        ],
      ],
    );
  }
}
