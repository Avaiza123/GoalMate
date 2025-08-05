import 'package:get/get.dart';
import 'package:goalmate/routes/route_names.dart';
import 'package:goalmate/view/screens/goal/goal_detail_screen.dart';
import 'package:goalmate/view/screens/splash/splash_screen.dart';
import 'package:goalmate/view/screens/auth/login_screen.dart';
import 'package:goalmate/view/screens/auth/signup_screen.dart';
import 'package:goalmate/view/screens/auth/forgot_password_screen.dart';
import 'package:goalmate/view/screens/goal/goal_list_screen.dart';
import 'package:goalmate/view/screens/goal/add_edit_goal_screen.dart';
import 'package:goalmate/view/screens/profile/profile_screen.dart';
import 'package:goalmate/view/screens/profile/edit_profile_screen.dart';
import 'package:goalmate/view/screens/settings/settings_screen.dart';

class AppRoutes {
  static final List<GetPage> routes = [
    GetPage(name: RouteNames.splash, page: () => const SplashScreen()),
    GetPage(name: RouteNames.login, page: () => LoginScreen()),
    GetPage(name: RouteNames.signup, page: () => SignupScreen()),
    GetPage(name: RouteNames.forgotPassword, page: () => ForgotPasswordScreen()),
    GetPage(name: RouteNames.goalList, page: () => GoalListScreen()),
    GetPage(name: RouteNames.addEditGoal, page: () => AddEditGoalScreen()),
    GetPage(name: RouteNames.goalDetail, page: () => GoalDetailScreen()),
    GetPage(name: RouteNames.profile, page: () => ProfileScreen()),
    GetPage(name: RouteNames.editProfile, page: () => EditProfileScreen()),
    GetPage(name: RouteNames.settings, page: () => SettingsScreen()),
  ];
}
