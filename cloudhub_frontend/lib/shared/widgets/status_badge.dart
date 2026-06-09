import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, this.small = false});

  final String status;
  final bool small;

  Color get _color => switch (status.toLowerCase()) {
        // Website statuses
        'active' => AppColors.statusActive,
        'inactive' => AppColors.statusInactive,
        'suspended' => AppColors.statusError,
        // Ticket statuses
        'open' => AppColors.primary,
        'in_progress' => AppColors.warning,
        'closed' => AppColors.statusInactive,
        'resolved' => AppColors.statusActive,
        // DNS / domain statuses
        'pending' => AppColors.warning,
        'failed' => AppColors.statusError,
        'expired' => AppColors.statusError,
        // Generic
        'enabled' => AppColors.statusActive,
        'disabled' => AppColors.statusInactive,
        'unknown' => AppColors.statusInactive,
        _ => AppColors.statusInactive,
      };

  String get _label => switch (status.toLowerCase()) {
        'in_progress' => 'In Progress',
        _ => status[0].toUpperCase() + status.substring(1),
      };

  @override
  Widget build(BuildContext context) {
    final size = small ? 11.0 : 12.0;
    final h = small ? 4.0 : 5.0;
    final v = small ? 2.0 : 3.0;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: h * 2, vertical: v),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: size - 4,
            height: size - 4,
            decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
          ),
          SizedBox(width: h),
          Text(
            _label,
            style: TextStyle(
              color: _color,
              fontSize: size,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class PriorityBadge extends StatelessWidget {
  const PriorityBadge({super.key, required this.priority});

  final String priority;

  Color get _color => switch (priority.toLowerCase()) {
        'critical' => const Color(0xFF7C0000),
        'high' => AppColors.error,
        'medium' => AppColors.warning,
        'low' => AppColors.success,
        _ => AppColors.textMuted,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        priority[0].toUpperCase() + priority.substring(1),
        style: TextStyle(
          color: _color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
