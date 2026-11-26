import 'package:material_ui/material_ui.dart';

import '../../app/routes.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_chip.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 40).clamp(
                    0.0,
                    double.infinity,
                  ),
                ),
                child: IntrinsicHeight(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Top Chip: Official Panchayat Platform
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: CustomChip.verified(
                          label: 'Community notice board',
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Center Logo & App Branding
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x14000000),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.account_balance,
                              size: 48,
                              color: AppColors.onPrimary,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'GramConnect',
                            textAlign: TextAlign.center,
                            style: AppTypography.displayLgMobile(
                              color: AppColors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Important information for your community',
                            style: AppTypography.bodyLg(
                              color: AppColors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          // Supported Languages chip
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(9999),
                              border: Border.all(
                                color: AppColors.outlineVariant,
                                width: 1,
                              ),
                            ),
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              children: [
                                const Icon(
                                  Icons.info_outline,
                                  size: 18,
                                  color: AppColors.primary,
                                ),
                                Text(
                                  'Offline demo • English',
                                  style: AppTypography.labelMd(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Bottom Actions
                      Column(
                        children: [
                          CustomButton(
                            label: 'Get started',
                            trailingIcon: Icons.arrow_forward,
                            onPressed: () {
                              Navigator.pushNamed(context, AppRoutes.login);
                            },
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Demo notices from your Gram Panchayat',
                            style: AppTypography.labelSm(
                              color: AppColors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
