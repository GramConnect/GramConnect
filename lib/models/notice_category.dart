import 'package:material_ui/material_ui.dart';

class NoticeCategory {
  final String id;
  final String title;
  final IconData icon;
  final Color containerColor;
  final Color iconColor;
  final bool isWide;

  const NoticeCategory({
    required this.id,
    required this.title,
    required this.icon,
    required this.containerColor,
    required this.iconColor,
    this.isWide = false,
  });
}
