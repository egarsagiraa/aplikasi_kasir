import 'package:get/get.dart';
import '../modules/auth/login_view.dart';
import '../modules/auth/register_view.dart';
import '../modules/home/home_view.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.LOGIN, page: () => LoginView()),
    GetPage(name: AppRoutes.REGISTER, page: () => RegisterView()),
    GetPage(name: AppRoutes.HOME, page: () => HomeView()),
  ];
}