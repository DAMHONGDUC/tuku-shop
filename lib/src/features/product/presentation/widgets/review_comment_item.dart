import 'package:tuku_shop/src/core/core.dart';
import 'package:tuku_shop/src/features/product/domain/domain.dart';
import 'package:material_ui/material_ui.dart';
import 'package:system_design/system_design.dart';
import 'package:system_design_media/system_design_media.dart';

const _kAssetsReviewSize = 100.0;

class ReviewCommentItem extends StatelessWidget {
  const ReviewCommentItem({
    super.key,
    required this.review,
    required this.isLast,
  });

  final ReviewComment review;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // User
            Text(
              review.userName,
              style: SDTextStyle.bodyStrong(context.palette),
            ),
            SizedBox(width: SDSpacingConstant.w6),
            // Rating
            Row(
              children: List.generate(5, (index) {
                return Icon(
                  index < review.rating.round()
                      ? Icons.star
                      : Icons.star_border,
                  color: context.palette.warning,
                  size: 14,
                );
              }),
            ),
            Spacer(),
            // Date
            Text(
              AppFormat.date(review.createdAt),
              style: SDTextStyle.caption(context.palette),
            ),
          ],
        ),
        SizedBox(height: SDSpacingConstant.h4),

        // Comment
        Text(review.comment, style: SDTextStyle.body(context.palette)),
        if (review.colorName.isNotEmpty || review.size.isNotEmpty) ...[
          SizedBox(height: SDSpacingConstant.h4),
          Text(
            context.loc.review_variation(
              [
                review.colorName,
                review.size,
              ].where((v) => v.isNotEmpty && v != 'One size').join(', '),
            ),
            style: SDTextStyle.caption(context.palette),
          ),
        ],

        SizedBox(height: SDSpacingConstant.h4),

        // Assets (max 2)
        if (review.assets.isNotEmpty) ...[
          SizedBox(height: SDSpacingConstant.h4),
          SizedBox(
            height: _kAssetsReviewSize,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: review.assets.length,
              separatorBuilder: (_, __) {
                return const SDHorizontalSpacing();
              },
              itemBuilder: (context, index) {
                final asset = review.assets[index];
                return GestureDetector(
                  onTap: () {
                    final items = review.assets
                        .map(
                          (e) => SDPreviewMediaConfig(
                            filePath: e.url,
                            isVideo: e.type == AssetType.video,
                            isAsset: e.url.contains('asset'),
                          ),
                        )
                        .toList();
                    SDPreviewMedia(
                      items: items,
                      initialIndex: index,
                      closeLabel: MaterialLocalizations.of(context)
                          .closeButtonTooltip,
                      playLabel: context.loc.common_play,
                      pauseLabel: context.loc.common_pause,
                    ).show(context);
                  },
                  child: asset.type == AssetType.image
                      ? SDImage(
                          image: SDPreviewMediaConfig(
                            filePath: asset.url,
                            isVideo: false,
                            isAsset: asset.url.contains('asset'),
                          ).image,
                          width: _kAssetsReviewSize,
                          height: _kAssetsReviewSize,
                          radius: SDSpacingConstant.r8,
                        )
                      : SDVideoPlaceholder(
                          config: SDPreviewMediaConfig(
                            filePath: asset.url,
                            isVideo: true,
                            isAsset: asset.url.contains('asset'),
                          ),
                          width: _kAssetsReviewSize,
                          height: _kAssetsReviewSize,
                          radius: SDSpacingConstant.r8,
                        ),
                );
              },
            ),
          ),
        ],

        if (!isLast) const SDVerticalSpacing(),
      ],
    );
  }
}
