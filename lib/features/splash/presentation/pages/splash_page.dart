import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:my_drivly/core/common/widgets/base_widget.dart';
import 'package:my_drivly/core/config/routes/route_path.dart';

import '../../../../core/custom_assets/assets.gen.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) context.go(RoutePath.dashboardPath);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      child: Center(
        child: Assets.images.imgLogo.svg(),
      ),
    );
  }
}
