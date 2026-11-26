import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../app/app_scope.dart';
import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../core/services/demo_fixtures.dart';
import '../../core/services/mock_auth_service.dart';
import '../../models/resident_user.dart';
import '../../widgets/common/custom_button.dart';

class LoginScreen extends StatefulWidget {
  final UserRole role;
  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  String? _demoCode;
  String? _error;
  bool get _admin => widget.role == UserRole.administrator;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  void _changeNumber() {
    AppScope.of(context).cancelVerification();
    setState(() {
      _demoCode = null;
      _error = null;
      _code.clear();
    });
  }

  void _requestCode() {
    final data = AppScope.of(context);
    try {
      final code = data.requestCode(_phone.text, widget.role);
      FocusScope.of(context).unfocus();
      setState(() {
        _demoCode = code;
        _error = null;
        _code.clear();
      });
    } on DemoException catch (error) {
      setState(() => _error = error.message);
    }
  }

  Future<void> _verify() async {
    final data = AppScope.of(context);
    if (_code.text.length != 4) {
      setState(() => _error = 'Enter the four digits shown in the demo code.');
      return;
    }
    try {
      if (data.verifyCode(_code.text, widget.role)) {
        if (mounted) AppRoutes.reset(context, AppRoutes.homeFor(widget.role));
      } else {
        await Navigator.of(context).pushNamed(AppRoutes.register);
        if (mounted && data.user == null) _changeNumber();
      }
    } on DemoException catch (error) {
      if (mounted) setState(() => _error = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AppScope.of(context).user;
    if (user != null) {
      return Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () =>
                AppRoutes.reset(context, AppRoutes.homeFor(user.role)),
            child: const Text('Return to your home'),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text('GramConnect', style: AppTypography.headlineMd()),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.account_balance, color: AppColors.primary),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              _admin
                  ? 'Panchayat administrator sign-in'
                  : 'Sign in with your mobile number',
              style: AppTypography.headlineLg(),
            ),
            const SizedBox(height: 8),
            Text(
              _admin
                  ? 'Use a demo number assigned to a Panchayat administrator.'
                  : 'Request a four-digit demo code. New residents can choose their village after verification.',
              style: AppTypography.bodyMd(),
            ),
            const SizedBox(height: 20),
            Card(
              semanticContainer: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      key: const ValueKey('mobile-number'),
                      controller: _phone,
                      enabled: _demoCode == null,
                      keyboardType: TextInputType.phone,
                      autocorrect: false,
                      enableSuggestions: false,
                      inputFormatters: [LengthLimitingTextInputFormatter(20)],
                      decoration: const InputDecoration(
                        labelText: 'Mobile number',
                        prefixText: '+91  ',
                      ),
                      onSubmitted: (_) => _requestCode(),
                    ),
                    if (_demoCode == null) ...[
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () {
                            _phone.text = _admin
                                ? DemoFixtures.adminPhone
                                : DemoFixtures.residentPhone;
                            setState(() => _error = null);
                          },
                          child: const Text('Use demo number'),
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 12),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          'Demo code: $_demoCode',
                          key: const ValueKey('demo-code'),
                          style: AppTypography.monoMd(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        key: const ValueKey('verification-code'),
                        controller: _code,
                        keyboardType: TextInputType.number,
                        autocorrect: false,
                        enableSuggestions: false,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Four-digit code',
                        ),
                        onSubmitted: (_) => _verify(),
                      ),
                      Wrap(
                        children: [
                          TextButton(
                            onPressed: _requestCode,
                            child: const Text('New code'),
                          ),
                          TextButton(
                            onPressed: _changeNumber,
                            child: const Text('Change number'),
                          ),
                        ],
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _error!,
                          style: AppTypography.bodyMd(color: AppColors.error),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    CustomButton(
                      label: _demoCode == null
                          ? 'Get demo code'
                          : 'Verify & continue',
                      trailingIcon: Icons.arrow_forward,
                      onPressed: _demoCode == null ? _requestCode : _verify,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              color: AppColors.secondaryContainer,
              child: ListTile(
                leading: const Icon(
                  Icons.info_outline,
                  color: AppColors.primary,
                ),
                title: const Text('Offline demo'),
                subtitle: const Text(
                  'Use fictional details. Codes appear on this device. No SMS is sent.',
                ),
              ),
            ),
            if (!_admin)
              TextButton.icon(
                onPressed: () {
                  _changeNumber();
                  Navigator.of(context).pushNamed(AppRoutes.adminLogin);
                },
                icon: const Icon(Icons.admin_panel_settings_outlined),
                label: const Text('Panchayat administrator sign-in'),
              ),
          ],
        ),
      ),
    );
  }
}
