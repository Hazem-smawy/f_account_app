import 'dart:async';
import 'dart:ui';
import 'package:account_app/constant/text_styles.dart';
import 'package:account_app/controller/pdf_controller.dart';
import 'package:background_fetch/background_fetch.dart';

import 'package:account_app/constant/colors.dart';
import 'package:account_app/controller/accgroup_controller.dart';

import 'package:account_app/controller/intro_controller.dart';
import 'package:account_app/controller/main_controller.dart';
import 'package:account_app/screen/app_gate/app_closed_screen.dart';
import 'package:account_app/screen/intro_screen/intro_screen.dart';
import 'package:account_app/screen/main_screen/main_screen.dart';
import 'package:account_app/service/app_gate_service.dart';
import 'package:account_app/service/auto_backup_service.dart';
import 'package:account_app/service/database/sitting_data.dart';

import 'package:account_app/widget/empty_accgroup_widget.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:timezone/data/latest.dart' as tz_data;

import 'firebase_options.dart';

@pragma('vm:entry-point')
void backgroundFetchHeadlessTask(HeadlessEvent task) async {
  String taskId = task.taskId;
  if (task.timeout) {
    BackgroundFetch.finish(taskId);
    return;
  }
  try {
    await AutoBackupService.runIfDue();
  } finally {
    BackgroundFetch.finish(taskId);
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  tz_data.initializeTimeZones();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Flutter error: ${details.exceptionAsString()}');
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint('Uncaught async error: $error\n$stack');
    return true;
  };

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  Get.put(AppGateController());
  Get.put(MainController());
  Get.put(PdfApi());

  // LicenseRegistry.addLicense(() async* {
  //   final license = await rootBundle.loadString('assets/fonts/OFL.txt');
  //   yield LicenseEntryWithLineBreaks(['google_fonts'], license);
  // });

  runApp(const MyApp());

  BackgroundFetch.registerHeadlessTask(backgroundFetchHeadlessTask);
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final IntroController introController = Get.find();

  @override
  void initState() {
    super.initState();
    initPlatformState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      // DeviceOrientation.landscapeLeft,
    ]);
  }

  @override
  dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeRight,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  Future<void> initPlatformState() async {
    await AutoBackupService.initNotifications();
    try {
      await BackgroundFetch.configure(
          BackgroundFetchConfig(
            minimumFetchInterval: 60 * 24,
            stopOnTerminate: false,
            enableHeadless: true,
            requiresBatteryNotLow: false,
            requiresCharging: false,
            requiresStorageNotLow: false,
            requiresDeviceIdle: false,
            requiredNetworkType: NetworkType.ANY,
          ), (String taskId) async {
        try {
          await AutoBackupService.runIfDue();
        } finally {
          BackgroundFetch.finish(taskId);
        }
      }, (String taskId) async {
        BackgroundFetch.finish(taskId);
      });

      final sitting = await SittingData().read(1);
      if (sitting?.isCopyOn ?? false) {
        await BackgroundFetch.start();
      } else {
        await BackgroundFetch.stop();
      }
    } catch (e) {
      debugPrint('BackgroundFetch setup failed: $e');
    }

    // The OS may skip background runs, so catch up when the app is opened.
    await AutoBackupService.runIfDue();
  }

// back btn

//end back btn
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'حساباتي',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: MyColors.containerColor,
        brightness: Brightness.light,
      ),
      builder: (context, child) {
        final gate = Get.find<AppGateController>();
        return Obx(
          () => Stack(
            children: [
              if (child != null) child,
              if (gate.blocked.value) const AppClosedScreen(),
            ],
          ),
        );
      },
      home: WillBackBtnWidget(introController: introController),
    );
  }
}

class WillBackBtnWidget extends StatelessWidget {
  const WillBackBtnWidget({
    super.key,
    required this.introController,
  });

  final IntroController introController;

  Future<bool?> _showExitBottomSheet(BuildContext context) async {
    return await showModalBottomSheet(
      backgroundColor: Colors.transparent,
      context: context,
      builder: (BuildContext context) {
        return Container(
          margin: const EdgeInsets.all(10),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
          decoration: const BoxDecoration(
            color: MyColors.containerColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
              bottomLeft: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
          ),
          child: _buildBottomSheet(context),
        );
      },
    );
  }

  Widget _buildBottomSheet(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          height: 10,
        ),
        Text(
          'هل انت متأكد من الخروج من التطبيق ؟',
          style: MyTextStyles.subTitle,
        ),
        const SizedBox(
          height: 5,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: <Widget>[
            TextButton(
              style: ButtonStyle(
                padding: WidgetStateProperty.all(
                  const EdgeInsets.symmetric(
                    horizontal: 8,
                  ),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop(true);
                SystemNavigator.pop();
              },
              child: Text(
                'نعم , متأكد',
                style: MyTextStyles.subTitle.copyWith(color: Colors.green[600]),
              ),
            ),
            TextButton(
              style: ButtonStyle(
                padding: WidgetStateProperty.all(
                  const EdgeInsets.symmetric(
                    horizontal: 8,
                  ),
                ),
              ),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'إلغاء',
                textAlign: TextAlign.right,
                style: MyTextStyles.subTitle.copyWith(color: Colors.red[600]),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (Get.find<AppGateController>().blocked.value) return;
        if (!didPop) _showExitBottomSheet(context);
      },
      child: Container(
        constraints: const BoxConstraints(maxWidth: 900),
        child: FutureBuilder(
          future: introController.readIntro(),
          initialData: true,
          builder: (BuildContext context, AsyncSnapshot snapshot) {
            if (snapshot.hasData &&
                ConnectionState.done == snapshot.connectionState) {
              return introController.introShow.value
                  ? ShowMyMainScreen()
                  : const MyEntroScreen();
            } else {
              return const Scaffold(
                body: Center(
                  child: CircularProgressIndicator.adaptive(),
                ),
              );
            }
          },
        ),
      ),
    );
  }
}

class ShowMyMainScreen extends StatelessWidget {
  ShowMyMainScreen({super.key});
  final AccGroupController accGroupController = Get.find();
  @override
  Widget build(BuildContext context) {
    return Obx(
      () => accGroupController.allAccGroups.isEmpty
          ? Scaffold(
              backgroundColor: MyColors.bg,
              body: EmptyAccGroupsWidget(),
            )
          : Scaffold(body: MyMainScreen()),
    );
  }
}
