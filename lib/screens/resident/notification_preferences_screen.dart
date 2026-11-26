import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/services/mock_auth_service.dart';
import '../../models/notice.dart';
import '../../models/resident_user.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/screen_feedback.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/navigation/resident_bottom_nav.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  Map<NoticePriority, bool>? _app;
  Map<NoticePriority, bool>? _sms;
  bool _saving = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final alerts = AppScope.of(context).user!.alerts;
    _app ??= {
      NoticePriority.normal: alerts.normalApp,
      NoticePriority.important: alerts.importantApp,
    };
    _sms ??= {
      NoticePriority.normal: alerts.normalSms,
      NoticePriority.important: alerts.importantSms,
    };
  }

  Future<void> _save() async {
    if (_saving) return;
    final data = AppScope.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await data.updatePreferences(
        AlertPreferences(
          normalApp: _app![NoticePriority.normal]!,
          normalSms: _sms![NoticePriority.normal]!,
          importantApp: _app![NoticePriority.important]!,
          importantSms: _sms![NoticePriority.important]!,
        ),
      );
      if (mounted) {
        Navigator.pop(context);
        showMessage(context, 'Preferences saved on this device.');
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
    child: Scaffold(
      appBar: AppBar(title: const Text('Notification preferences')),
      bottomNavigationBar: ResidentBottomNav(
        beforeNavigate: () async => !_saving,
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Choose how you hear about notices',
              style: AppTypography.headlineMd(),
            ),
            const SizedBox(height: 6),
            Text(
              'These choices apply to new alerts. Active notices always appear on your village notice board. SMS choices are saved for future delivery support.',
              style: AppTypography.bodyMd(),
            ),
            const SizedBox(height: 16),
            for (final priority in [
              NoticePriority.normal,
              NoticePriority.important,
            ])
              Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                      child: StatusBadge.priority(priority),
                    ),
                    SwitchListTile(
                      key: ValueKey('${priority.name}-app'),
                      title: const Text('In-app alerts'),
                      value: _app![priority]!,
                      onChanged: _saving
                          ? null
                          : (value) => setState(() => _app![priority] = value),
                    ),
                    SwitchListTile(
                      key: ValueKey('${priority.name}-sms'),
                      title: const Text('SMS preference'),
                      value: _sms![priority]!,
                      onChanged: _saving
                          ? null
                          : (value) => setState(() => _sms![priority] = value),
                    ),
                  ],
                ),
              ),
            Card(
              color: AppColors.errorContainer,
              child: ListTile(
                leading: const Icon(
                  Icons.warning_amber,
                  color: AppColors.error,
                ),
                title: const Text('Emergency alerts'),
                subtitle: const Text(
                  'In-app alerts are always active. The demo records an SMS request for emergencies.',
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    _error!,
                    style: AppTypography.bodyMd(color: AppColors.error),
                  ),
                ),
              ),
            CustomButton(
              label: _saving ? 'Saving…' : 'Save preferences',
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    ),
  );
}
