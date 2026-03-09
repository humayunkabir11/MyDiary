import 'package:get_it/get_it.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import '../../features/auth/auth_injector.dart';
import '../../features/home/home_injector.dart';
import '../../features/splash/splash_injector.dart';

import '../config/routes/app_route.dart';
import '../config/routes/route_path.dart';
import '../config/strings/api_endpoint.dart';
import '../network/api_client.dart';
import '../network/connection_checker.dart';
import '../services/hive_service.dart';
import '../storage/secure_keys.dart';
import '../storage/secure_storage_service.dart';

part 'injector.dart';