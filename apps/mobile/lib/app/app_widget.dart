import 'package:get/get.dart';

import 'config/material.dart';
import 'config/app_colors.dart';
import 'config/app_pages.dart';
import 'config/app_routes.dart';
import 'custom_widgets/dialogs.dart';

class NeedoraApp extends StatelessWidget {
  const NeedoraApp({super.key, this.initialRoute = AppRoutes.splash});

  /// Tests start the app on a given screen; the real app starts on splash.
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Needora',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messengerKey,
      initialRoute: initialRoute,
      getPages: AppPages.pages,
      defaultTransition: Transition.rightToLeft,
      transitionDuration: const Duration(milliseconds: 260),
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        scaffoldBackgroundColor: AppColors.white,
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.blue, primary: AppColors.blue),
        splashFactory: InkRipple.splashFactory,
      ),
      builder: (context, child) {
        // Keep text readable but stop very large system font sizes from
        // breaking the fixed layouts (spec allows up to 130%).
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(textScaler: media.textScaler.clamp(maxScaleFactor: 1.3)),
          child: child!,
        );
      },
    );
  }
}
