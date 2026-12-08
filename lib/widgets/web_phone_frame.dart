// In a wide browser window the app keeps the shape it has on a phone.

import 'package:flutter/material.dart';

import 'live/live_picture.dart';

class WebPhoneFrame extends StatelessWidget {
  const WebPhoneFrame({super.key, required this.child});

  static const double width = 480;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final wide = media.size.width > 600;
    // The same tree for both sizes, so resizing keeps the open page.
    return Stack(
      textDirection: TextDirection.ltr,
      alignment: Alignment.center,
      children: [
        if (wide)
          const Positioned.fill(
            child: LivePicture('assets/live/library.webp',
                shade: 0.7),
          ),
        Center(
          key: const ValueKey('app'),
          child: SizedBox(
            width: wide ? width : media.size.width,
            child: MediaQuery(
              data: wide
                  ? media.copyWith(size: Size(width, media.size.height))
                  : media,
              child: ClipRect(child: child),
            ),
          ),
        ),
      ],
    );
  }
}
