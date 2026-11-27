import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';

enum AttendanceStatus {
  present('Present', AppColors.adminSuccessGreen),
  absent('Absent', AppColors.adminAlertRed),
  late('Late', AppColors.adminCoralOrange),
  leave('Leave', Color(0xFF2563EB));

  const AttendanceStatus(this.label, this.color);
  final String label;
  final Color color;
}
