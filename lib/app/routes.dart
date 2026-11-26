import 'package:material_ui/material_ui.dart';

import '../models/notice.dart';
import '../models/resident_user.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/registration_screen.dart';
import '../screens/panchayat/admin_profile_screen.dart';
import '../screens/panchayat/create_notice_screen.dart';
import '../screens/panchayat/manage_notices_screen.dart';
import '../screens/panchayat/notice_published_confirmation_screen.dart';
import '../screens/panchayat/panchayat_dashboard_screen.dart';
import '../screens/resident/notice_categories_screen.dart';
import '../screens/resident/notice_details_screen.dart';
import '../screens/resident/notification_preferences_screen.dart';
import '../screens/resident/notifications_screen.dart';
import '../screens/resident/resident_home_screen.dart';
import '../screens/resident/resident_profile_screen.dart';
import '../screens/splash/splash_screen.dart';
import 'app_scope.dart';

class AppRoutes {
  static const splash = '/';
  static const login = '/login';
  static const adminLogin = '/admin-login';
  static const register = '/register';
  static const residentHome = '/resident-home';
  static const noticeCategories = '/notice-categories';
  static const noticeList = '/notice-list';
  static const noticeDetails = '/notice-details';
  static const notifications = '/notifications';
  static const residentProfile = '/resident-profile';
  static const notificationPreferences = '/notification-preferences';
  static const panchayatDashboard = '/panchayat-dashboard';
  static const createNotice = '/create-notice';
  static const manageNotices = '/manage-notices';
  static const adminProfile = '/admin-profile';
  static const noticePublishedConfirmation = '/notice-published-confirmation';

  static String homeFor(UserRole role) =>
      role == UserRole.resident ? residentHome : panchayatDashboard;

  static void reset(BuildContext context, String destination) =>
      Navigator.of(context)
          .pushNamedAndRemoveUntil(destination, (route) => false);

  static void openTab(
    BuildContext context,
    String destination, {
    Object? arguments,
  }) {
    final user = AppScope.of(context).user;
    if (user == null) return;
    final root = homeFor(user.role);
    final navigator = Navigator.of(context);
    if (ModalRoute.of(context)?.settings.name == destination) return;
    navigator.popUntil((route) => route.settings.name == root || route.isFirst);
    if (destination != root) {
      navigator.pushNamed(destination, arguments: arguments);
    }
  }

  static Route<dynamic> generate(RouteSettings settings) {
    final name = settings.name;
    final argument = settings.arguments;
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) {
        final role = AppScope.of(context).user?.role;
        final requiredRole = switch (name) {
          residentHome ||
          noticeCategories ||
          noticeList ||
          notifications ||
          residentProfile ||
          notificationPreferences => UserRole.resident,
          panchayatDashboard ||
          createNotice ||
          manageNotices ||
          adminProfile ||
          noticePublishedConfirmation => UserRole.administrator,
          _ => null,
        };
        if ((requiredRole != null && role != requiredRole) ||
            (name == noticeDetails && role == null)) {
          return _Unavailable(
            message: role == null
                ? 'Sign in to open this page.'
                : 'This page is unavailable for your account.',
            destination: role == null ? login : homeFor(role),
            label: role == null ? 'Go to sign in' : 'Go to your home',
          );
        }
        return switch (name) {
          splash => const SplashScreen(),
          login => const LoginScreen(role: UserRole.resident),
          adminLogin => const LoginScreen(role: UserRole.administrator),
          register =>
            AppScope.of(context).canRegister
                ? const RegistrationScreen()
                : const _Unavailable(
                    message:
                        'Verify a resident demo number before registering.',
                    destination: login,
                    label: 'Go to sign in',
                  ),
          residentHome => const ResidentHomeScreen(),
          noticeCategories => const NoticeCategoriesScreen(),
          noticeList => NoticeListScreen(
            category: argument is String ? argument : null,
          ),
          noticeDetails => NoticeDetailsScreen(
            noticeId: argument is String ? argument : null,
          ),
          notifications => const NotificationsScreen(),
          residentProfile => const ResidentProfileScreen(),
          notificationPreferences => const NotificationPreferencesScreen(),
          panchayatDashboard => const PanchayatDashboardScreen(),
          createNotice => CreateNoticeScreen(
            noticeId: argument is String ? argument : null,
          ),
          manageNotices => ManageNoticesScreen(
            initialStatus: argument is NoticeStatus
                ? argument
                : NoticeStatus.active,
          ),
          adminProfile => const AdminProfileScreen(),
          noticePublishedConfirmation => NoticePublishedConfirmationScreen(
            noticeId: argument is String ? argument : null,
          ),
          _ => _Unavailable(
            message: 'Page unavailable.',
            destination: role == null ? login : homeFor(role),
            label: role == null ? 'Go to sign in' : 'Go to your home',
          ),
        };
      },
    );
  }
}

class _Unavailable extends StatelessWidget {
  final String message;
  final String destination;
  final String label;

  const _Unavailable({
    required this.message,
    required this.destination,
    required this.label,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('GramConnect')),
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center),
              TextButton(
                onPressed: () => AppRoutes.reset(context, destination),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
