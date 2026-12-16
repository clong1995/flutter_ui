import 'package:flutter/widgets.dart';
import 'package:rpx/ext.dart';
import 'package:ui_cache_image/ui_cache_image.dart';

class UiAvatarGroup extends StatelessWidget {
  const new({required this.images, this.spacing, this.thumbnail = false});

  final List<String> images;
  final bool thumbnail;
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: const Color(0xFFEEEEEE),
      borderRadius: .circular(5.r),
      border: .all(color: const Color(0xFFEEEEEE))
    );

    if (images.isEmpty) {
      return Container(
        /*width: double.infinity,
        height: double.infinity*/
        clipBehavior: .antiAlias,
        decoration: decoration,
      );
    }

    final s = spacing ?? 2.r;
    if (images.length == 1) {
      return Container(
        clipBehavior: .antiAlias,
        decoration: decoration,
        child: UiCacheImage(images[0], fit: .cover),
      );
    }

    var crossAxisCount = 1;
    var count = 1;
    if (images.length <=4 ) {
      crossAxisCount = 2;
      count = 4;
    } else if (images.length > 4 ) {
      crossAxisCount = 3;
      count = 9;
    }

    final avatar = images.take(count).toList();
    return Container(
      padding: .all(s),
      clipBehavior: .antiAlias,
      decoration: decoration,
      child: GridView.count(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: s,
        crossAxisSpacing: s,
        children: avatar
            .map(
              (e) => UiCacheImage(e, fit: .cover, thumbnail: thumbnail),
        )
            .toList(),
      ),
    );
  }
}
