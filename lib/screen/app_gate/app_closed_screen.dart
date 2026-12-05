import 'package:account_app/constant/colors.dart';
import 'package:account_app/constant/text_styles.dart';
import 'package:account_app/service/app_gate_service.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class AppClosedScreen extends StatelessWidget {
  const AppClosedScreen({super.key});

  Future<void> _openWhatsApp(String phone) async {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return;

    final appUri = Uri.parse('whatsapp://send?phone=$digits');
    if (await canLaunchUrl(appUri)) {
      await launchUrl(appUri, mode: LaunchMode.externalApplication);
      return;
    }

    final webUri = Uri.parse('https://wa.me/$digits');
    await launchUrl(webUri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final gate = Get.find<AppGateController>();
    return PopScope(
      canPop: false,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: MyColors.bg,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  const Spacer(),
                  Image.asset(
                    'assets/images/logo.png',
                    width: 88,
                    height: 88,
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'التطبيق مغلق',
                    textAlign: TextAlign.center,
                    style: MyTextStyles.title1.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 12),
                  Obx(
                    () => Text(
                      gate.message.value,
                      textAlign: TextAlign.center,
                      style: MyTextStyles.title2.copyWith(
                        fontWeight: FontWeight.w500,
                        height: 1.6,
                        color: MyColors.secondaryTextColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Obx(
                    () => SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xff25D366),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => _openWhatsApp(gate.whatsapp.value),
                        icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 20),
                        label: Text(
                          'مراسلة عبر واتساب',
                          style: MyTextStyles.title2.copyWith(
                            color: Colors.white,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Obx(
                    () => Text(
                      gate.deviceId.value.isEmpty
                          ? ''
                          : 'رقم الجهاز: ${gate.deviceId.value}',
                      textAlign: TextAlign.center,
                      style: MyTextStyles.body.copyWith(fontSize: 11),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
