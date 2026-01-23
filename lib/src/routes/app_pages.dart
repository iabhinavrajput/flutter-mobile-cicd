import 'package:get/get.dart';
import 'package:todo/src/bindings/forgot/forgot_view_binding.dart';
import 'package:todo/src/bindings/home/home_view_binding.dart';
import 'package:todo/src/bindings/login/login_view_binding.dart';
import 'package:todo/src/bindings/profile/profile_view_binding.dart';
import 'package:todo/src/bindings/singup/signup_view_binding.dart';
import 'package:todo/src/bindings/splash/splash_view_binding.dart';
import 'package:todo/src/routes/app_routes.dart';
import 'package:todo/src/views/auth/forgot/forgot_view.dart';
import 'package:todo/src/views/auth/login/login_view.dart';
import 'package:todo/src/views/auth/singnup/singnup_view.dart';
import 'package:todo/src/views/home/home_view.dart';
import 'package:todo/src/views/home/profile/profile_view.dart';
import 'package:todo/src/views/splash/splash_view.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => SplashView(),
      binding: SplashViewBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => LoginView(),
      binding: LoginViewBinding(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => HomeView(),
      binding: HomeViewBinding(),
    ),
    GetPage(
      name: AppRoutes.signup,
      page: () => SingnupView(),
      binding: SignupViewBinding(),
    ),
    GetPage(
      name: AppRoutes.forogt,
      page: () => ForgotView(),
      binding: ForgotViewBinding(),
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => ProfileView(),
      binding: ProfileViewBinding(),
    ),
  ];
}
