import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:my_drivly/core/common/widgets/base_widget.dart';
import 'package:my_drivly/core/common/widgets/buttons/custom_button.dart';
import 'package:my_drivly/core/config/color/app_colors.dart';
import 'package:my_drivly/core/config/theme/style.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../core/config/routes/route_path.dart';
import '../../../../core/custom_assets/assets.gen.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;

  final onboardingData = [
    {
      "image": Assets.images.imgOnb1.path,
      "title": "Find Your Perfect Driving Instructor",
      "description":
          "Learn confidently with certified instructors near you. Book lessons, manage your schedule all in one app.",
    },
    {
      "image": Assets.images.imgOnb2.path,
      "title": "Grow Your Instructor Business",
      "description":
          "Get more learners, manage bookings, and receive secure payments easily through My Drivly.",
    },
    {
      "image": Assets.images.imgOnb3.path,
      "title": "Contribute in the Future of Driving Education",
      "description":
          "Join My Drivly as an contributor. Earn annual returns as the platform grows across Australia.",
    },
  ];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      child: Scaffold(
        body: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: onboardingData.length,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                final data = onboardingData[index];
                return Padding(
                  padding: const .all(16.0),
                  child: Column(
                    mainAxisAlignment: .start,
                    crossAxisAlignment: .center,
                    children: [
                      //-------------------image
                      Image.asset(
                        data["image"]!,
                        height: 350.h,
                        width: .infinity,
                      ),

                      //-------------------title
                      Text(
                        data["title"]!,
                        textAlign: .center,
                        style: interSemiBold.copyWith(
                          fontSize: 20.sp,
                          color: AppColors.primaryTextColor,
                          letterSpacing: -0.5,
                        ),
                      ),

                      //-------------------description
                      const Gap(4),
                      Expanded(
                        child: Text(
                          data["description"]!,
                          textAlign: .center,
                          style: interRegular.copyWith(
                            fontSize: 14.sp,
                            color: AppColors.secondaryTextColor,
                            letterSpacing: 0,
                          ),
                        ),
                      ),

                      const Gap(16),
                      CustomButton(
                        onPressed: () {
                          if (index < onboardingData.length - 1) {
                            _pageController.nextPage(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                            );
                          } else {
                            context.goNamed(RoutePath.loginPage);
                          }
                        },
                        text: "Next",
                      ),

                      const Gap(12),
                      CustomButton(
                        onPressed: () {
                          context.goNamed(RoutePath.loginPage);
                        },
                        text: "Skip",
                        backgroundColor: Colors.transparent,
                        borderColor: AppColors.primaryColor,
                        textColor: AppColors.primaryColor,
                      ),
                      const Gap(16),
                    ],
                  ),
                );
              },
            ),
            Positioned(
              top: 330.h,
              left: 0,
              right: 0,
              child: Container(
                width: double.infinity,
                alignment: Alignment.center,
                margin: const .symmetric(vertical: 6),
                child: SmoothPageIndicator(
                  controller: _pageController,
                  count: 3,
                  effect: const ExpandingDotsEffect(
                    dotColor: Colors.white,
                    activeDotColor: AppColors.primaryColor,
                    dotHeight: 6,
                    dotWidth: 6,
                    expansionFactor: 5,
                    spacing: 4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
