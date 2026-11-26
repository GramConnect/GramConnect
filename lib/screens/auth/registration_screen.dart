import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/services/demo_fixtures.dart';
import '../../core/services/mock_auth_service.dart';
import '../../widgets/common/custom_button.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _name = TextEditingController();
  String? _panchayat;
  String? _village;
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_saving) return;
    if (_panchayat == null || _village == null) {
      setState(() => _error = 'Choose your Gram Panchayat and village.');
      return;
    }
    final data = AppScope.of(context);
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await data.register(_name.text, _panchayat!, _village!);
      if (mounted && data.user != null) {
        AppRoutes.reset(context, AppRoutes.residentHome);
      }
    } on DemoException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final villages =
        DemoFixtures.panchayats[_panchayat]?.villages ??
        const <String, String>{};
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: const Text('Create resident account')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Find your community', style: AppTypography.headlineLg()),
              const SizedBox(height: 8),
              const Text(
                'Choose a demo Gram Panchayat and village to see the notices that apply to you.',
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _name,
                enabled: !_saving,
                maxLength: 60,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Name (use fictional details)',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _panchayat,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Gram Panchayat'),
                items: [
                  for (final community in DemoFixtures.panchayats.values)
                    DropdownMenuItem(
                      value: community.id,
                      child: Text(
                        community.name,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: _saving
                    ? null
                    : (value) => setState(() {
                        _panchayat = value;
                        _village = null;
                      }),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: ValueKey(_panchayat),
                initialValue: _village,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Village'),
                items: [
                  for (final village in villages.entries)
                    DropdownMenuItem(
                      value: village.key,
                      child: Text(village.value),
                    ),
                ],
                onChanged: villages.isEmpty || _saving
                    ? null
                    : (value) => setState(() => _village = value),
              ),
              const SizedBox(height: 16),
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
                label: _saving ? 'Creating account…' : 'Create account',
                onPressed: _saving ? null : _register,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
