import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/config/material.dart';
import 'app/app_widget.dart';
import 'app/repository/customer_repository.dart';
import 'app/repository/pro_repository.dart';
import 'app/repository/session_repository.dart';
import 'app/services/api_client.dart';
import 'app/services/live_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final prefs = await SharedPreferences.getInstance();
  final api = Get.put(ApiClient(prefs), permanent: true);
  Get.put(LiveService(api), permanent: true);
  Get.put(SessionRepository(prefs), permanent: true);
  Get.put(CustomerRepository(), permanent: true);
  Get.put(ProRepository(), permanent: true);

  runApp(const NeedoraApp());
}
