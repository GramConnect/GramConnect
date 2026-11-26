import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/services/demo_fixtures.dart';
import '../../core/services/mock_auth_service.dart';
import '../../models/resident_user.dart';
import '../../widgets/common/screen_feedback.dart';
import '../../widgets/headers/resident_header.dart';
import '../../widgets/navigation/resident_bottom_nav.dart';

class ResidentProfileScreen extends StatelessWidget {
  const ResidentProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final data = AppScope.of(context);
    final user = data.user!;
    final community = data.community!;
    final initials = user.name
        .split(RegExp(r'\s+'))
        .take(2)
        .map((name) => name.characters.first)
        .join()
        .toUpperCase();
    return Scaffold(
      appBar: const ResidentHeader(),
      bottomNavigationBar: const ResidentBottomNav(
        currentTab: ResidentTab.profile,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.secondaryContainer,
                        child: Text(
                          initials,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      title: Text(user.name, style: AppTypography.headlineMd()),
                      subtitle: Text(
                        'Demo resident • ending in ${user.phone.substring(user.phone.length - 4)}',
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (_) => _EditProfile(user),
                        ),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit profile'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    ListTile(
                      title: Text(
                        'Your community',
                        style: AppTypography.titleLg(),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.location_on_outlined),
                      title: Text(community.villageLabel(user.villageId)),
                      subtitle: Text(community.name),
                    ),
                    ListTile(
                      leading: const Icon(Icons.map_outlined),
                      title: Text(community.location),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                  children: [
                    ListTile(
                      title: Text(
                        'Language and alerts',
                        style: AppTypography.titleLg(),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.translate),
                      title: Text(
                        'Preferred language: ${user.preferredLanguage}',
                      ),
                      subtitle: const Text('Demo screens are in English.'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.notifications_outlined),
                      title: const Text('Notification preferences'),
                      subtitle: Text(
                        'Routine in-app alerts ${user.alerts.anyApp ? 'on' : 'off'} • Routine SMS preference ${user.alerts.anySms ? 'on' : 'off'}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pushNamed(
                        context,
                        AppRoutes.notificationPreferences,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              icon: const Icon(Icons.admin_panel_settings_outlined),
              label: const Text('Switch to administrator sign-in'),
              onPressed: () =>
                  endDemoSession(context, switchRole: UserRole.administrator),
            ),
            TextButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Sign out'),
              onPressed: () => endDemoSession(context),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> endDemoSession(
  BuildContext context, {
  UserRole? switchRole,
}) async {
  final switching = switchRole != null;
  final confirmed = await confirmAction(
    context,
    title: switching ? 'Switch accounts?' : 'Sign out?',
    message: switching
        ? 'You’ll sign out of this account and verify the other account.'
        : 'You’ll need a new demo code to sign in again.',
    action: switching ? 'Switch accounts' : 'Sign out',
  );
  if (!confirmed || !context.mounted) return;
  AppScope.of(context).signOut();
  ScaffoldMessenger.of(context).clearSnackBars();
  AppRoutes.reset(
    context,
    switchRole == UserRole.administrator
        ? AppRoutes.adminLogin
        : AppRoutes.login,
  );
}

class _EditProfile extends StatefulWidget {
  final ResidentUser user;
  const _EditProfile(this.user);

  @override
  State<_EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<_EditProfile> {
  late String _name = widget.user.name;
  late String _language = widget.user.preferredLanguage;
  String? _error;
  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    final data = AppScope.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await data.updateProfile(_name, _language);
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.pop(context);
        showMessage(context, 'Profile saved on this device.');
      }
    } on DemoException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      title: const Text('Edit profile'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            initialValue: _name,
            enabled: !_saving,
            maxLength: 60,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Name'),
            onChanged: (value) => _name = value,
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: _language,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Preferred language'),
            items: [
              for (final language in DemoFixtures.languages)
                DropdownMenuItem(value: language, child: Text(language)),
            ],
            onChanged: _saving
                ? null
                : (value) => setState(() => _language = value!),
          ),
          const SizedBox(height: 8),
          const Text('The demo displays screens in English.'),
          if (_error != null)
            Text(_error!, style: AppTypography.bodyMd(color: AppColors.error)),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving…' : 'Save profile'),
        ),
      ],
    ),
  );
}
