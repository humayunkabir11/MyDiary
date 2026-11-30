import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:my_drivly/core/common/widgets/base_widget.dart';
import '../../../../core/common/widgets/buttons/custom_button.dart';
import '../../../../core/config/color/app_colors.dart';
import '../../../../core/custom_assets/assets.gen.dart';

class AuthPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BaseWidget(
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Gap(100),
                Assets.images.imgLogo.svg(),
                const Gap(20),
                const Text(
                  "Welcome to My Drivly",
                  style: TextStyle(
                    fontSize: 24,
                    color: Color(0xff1C1C1E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Text(
                  "Login to Continue",
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xff6B6B73),
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const Gap(40),

                // --- Phone Number Input Section ---
                Align(
                  alignment: Alignment.centerLeft,
                  child: RichText(
                    text: const TextSpan(
                      text: "Phone Number",
                      style: TextStyle(
                        color: Color(0xff1A1A1A),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      children: [
                        TextSpan(
                          text: " *",
                          style: TextStyle(color: Color(0xff375DFB)),
                        ),
                      ],
                    ),
                  ),
                ),
                const Gap(8),
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(100),
                    //border: Border.all(color: const Color(0xffE5E5EA)),
                  ),
                  child: Row(
                    children: [
                      // Country Code Picker Simulation
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: [
                            SvgPicture.asset(
                              'assets/icons/flags_au.svg',
                            ), // Australia Flag
                            const Gap(4),
                            const Text(
                              "+61",
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xff1A1A1A),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const Icon(Icons.keyboard_arrow_down, size: 20),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 48,
                        color: const Color(0xffB2B2B2),
                      ),

                      Expanded(
                        child: TextFormField(

                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xff1A1A1A),
                            fontWeight: FontWeight.w400,
                          ),
                          keyboardType: TextInputType.phone,
                          decoration:  InputDecoration(
                            hintText: "04 1234 1234",
                            hintStyle: TextStyle(color: Colors.grey),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            border: InputBorder.none,
                          ),

                        ),
                      ),
                    ],
                  ),
                ),
                const Gap(8),
                // Error/Info Message
                const Row(
                  children: [
                    Icon(Icons.info, size: 16, color: Color(0xff525866)),
                    Gap(4),
                    Text(
                      "Entry your valid phone number",
                      style: TextStyle(color: Color(0xff525866), fontSize: 12),
                    ),
                  ],
                ),

                const Gap(40),

                // --- Buttons Section ---
                CustomButton(
                  onPressed: () {

                  },
                  text: "Continue",
                ),
                const Gap(12),
                CustomButton(
                  onPressed: () {

                  },
                  text: "Continue as Guest",
                  backgroundColor: Colors.transparent,
                  borderColor: AppColors.primaryColor,
                  textColor: AppColors.primaryColor,
                ),

                const Gap(24),
                // Sign up Link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account? ",
                      style: TextStyle(color: Color(0xff1C1C1E,),fontSize: 16,fontWeight: FontWeight.w400),
                    ),
                    GestureDetector(
                      onTap: () {},
                      child: const Text(
                        "Sign up",
                        style: TextStyle(
                          color: Color(0xff1C1C1E),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const Gap(20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
