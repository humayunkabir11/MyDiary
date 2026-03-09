import 'package:flutter/material.dart';

import '../../custom_assets/assets.gen.dart';

class BaseWidget extends StatelessWidget {
  final Widget child;
  const BaseWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          left: 0,
          right: 0,
          bottom: 0,
          top: 0,
          child: Assets.images.imgBg.image(fit: .cover),
        ),
        Positioned.fill(
          top: 0,
          left: 0,
          right: 0,
          bottom: 0,
          child: child,
        ),
      ],
    );
  }
}
