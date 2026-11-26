import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../models/notice.dart';
import '../../models/notice_category.dart';
import '../../models/resident_user.dart';
import '../utils/date_formatter.dart';

class DemoFixtures {
  static const panchayats = {
    'sundarpur': Panchayat(
      'sundarpur',
      'Sundarpur Gram Panchayat',
      'Sehore Block • Bhopal District',
      {
        'rampur': 'Rampur Village',
        'kishanpur': 'Kishanpur Village',
        'devgaon': 'Devgaon Village',
      },
    ),
    'anandpur': Panchayat(
      'anandpur',
      'Anandpur Gram Panchayat',
      'Anandpur Block • Demo District',
      {'nayanagar': 'Nayanagar Village', 'lakshmipur': 'Lakshmipur Village'},
    ),
  };

  // Fictional demo identifiers. The app never contacts these numbers.
  static const residentPhone = '9000000001';
  static const adminPhone = '9000000002';
  static const secondAdminPhone = '9000000003';
  static const resident = ResidentUser(
    name: 'Ramesh Verma',
    phone: residentPhone,
    panchayatId: 'sundarpur',
    villageId: 'rampur',
  );
  static const admins = {
    adminPhone: ResidentUser(
      name: 'Sunita Devi',
      phone: adminPhone,
      panchayatId: 'sundarpur',
      role: UserRole.administrator,
    ),
    secondAdminPhone: ResidentUser(
      name: 'Meera Singh',
      phone: secondAdminPhone,
      panchayatId: 'anandpur',
      role: UserRole.administrator,
    ),
  };
  static const languages = ['English', 'Hindi', 'Marathi', 'Other'];

  static List<Notice> notices(DateTime now) {
    Notice make(
      String id,
      String title,
      String description,
      String category,
      NoticePriority priority,
      int days, {
      String? village,
      int? expiryDays,
      bool draft = false,
      String panchayat = 'sundarpur',
    }) {
      final expiry = expiryDays == null
          ? null
          : DateFormatter.expiryAfter(
              DateFormatter.dateFromInstant(now)
                  .add(Duration(days: expiryDays)),
            );
      return Notice(
        id: id,
        title: title,
        description: description,
        category: category,
        priority: priority,
        panchayatId: panchayat,
        villageId: village,
        publishedAt: draft
            ? null
            : now.subtract(Duration(days: days, hours: 1)),
        expiresAt: expiry,
        smsAlert: priority == NoticePriority.emergency,
      );
    }

    return [
      make(
        '1',
        'Heavy Rainfall & Low-Lying Area Alert',
        'Avoid the river culvert road during heavy rain. Shelter is open at Panchayat Bhawan.',
        'Emergency',
        NoticePriority.emergency,
        0,
        expiryDays: 3,
      ),
      make(
        '2',
        'Overhead Tank Cleaning in Ward 3 & 4',
        'Water supply will pause from 10 AM to 2 PM on the last valid day for tank cleaning.',
        'Water',
        NoticePriority.important,
        1,
        village: 'rampur',
        expiryDays: 2,
      ),
      make(
        '3',
        'Free Eye Checkup Camp at Panchayat Bhawan',
        'Visit the district hospital team from 9 AM to 3 PM on the last valid day.',
        'Health',
        NoticePriority.normal,
        2,
        expiryDays: 5,
      ),
      make(
        '4',
        'PM-KISAN e-KYC Camp',
        'Complete e-KYC at the Common Service Centre near the school.',
        'Government Schemes',
        NoticePriority.normal,
        3,
        expiryDays: 7,
      ),
      make(
        '5',
        '11 kV Feeder Maintenance Completed',
        'Feeder maintenance completed. Power supply is restored.',
        'Electricity',
        NoticePriority.normal,
        8,
        expiryDays: -4,
      ),
      make(
        '6',
        'Rabi Seed Distribution Window',
        'Subsidised seed packets were available at the agriculture extension desk.',
        'Agriculture',
        NoticePriority.normal,
        9,
        expiryDays: -2,
      ),
      make(
        '7',
        'Gram Sabha Meeting at 11 AM',
        'Residents of Rampur, Kishanpur and Devgaon are invited to the Gram Sabha at Panchayat Bhawan.',
        'General & Gram Sabha',
        NoticePriority.important,
        0,
        draft: true,
      ),
      make(
        '8',
        'Library Registration at Panchayat Bhawan',
        'Bring your library card to renew your membership at the Panchayat Bhawan.',
        'Education',
        NoticePriority.normal,
        1,
        panchayat: 'anandpur',
      ),
    ];
  }

  static const categories = <NoticeCategory>[
    NoticeCategory(
      id: 'emergency',
      title: 'Emergency',
      icon: Icons.emergency,
      containerColor: AppColors.errorContainer,
      iconColor: AppColors.error,
    ),
    NoticeCategory(
      id: 'health',
      title: 'Health',
      icon: Icons.local_hospital_outlined,
      containerColor: AppColors.secondaryContainer,
      iconColor: AppColors.primary,
    ),
    NoticeCategory(
      id: 'water',
      title: 'Water',
      icon: Icons.water_drop_outlined,
      containerColor: AppColors.infoContainer,
      iconColor: AppColors.onInfoContainer,
    ),
    NoticeCategory(
      id: 'electricity',
      title: 'Electricity',
      icon: Icons.bolt,
      containerColor: AppColors.warningContainer,
      iconColor: AppColors.onWarningContainer,
    ),
    NoticeCategory(
      id: 'education',
      title: 'Education',
      icon: Icons.school_outlined,
      containerColor: AppColors.secondaryContainer,
      iconColor: AppColors.primary,
    ),
    NoticeCategory(
      id: 'jobs',
      title: 'Jobs & MGNREGA',
      icon: Icons.work_outline,
      containerColor: AppColors.secondaryContainer,
      iconColor: AppColors.primary,
    ),
    NoticeCategory(
      id: 'agriculture',
      title: 'Agriculture',
      icon: Icons.agriculture,
      containerColor: AppColors.successContainer,
      iconColor: AppColors.onSuccessContainer,
    ),
    NoticeCategory(
      id: 'schemes',
      title: 'Government Schemes',
      icon: Icons.account_balance_outlined,
      containerColor: AppColors.secondaryContainer,
      iconColor: AppColors.primary,
    ),
    NoticeCategory(
      id: 'general',
      title: 'General & Gram Sabha',
      icon: Icons.campaign_outlined,
      containerColor: AppColors.surfaceContainer,
      iconColor: AppColors.onSurface,
      isWide: true,
    ),
  ];
}
