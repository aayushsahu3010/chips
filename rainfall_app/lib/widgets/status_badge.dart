// lib/widgets/status_badge.dart
import 'package:flutter/material.dart';
import '../models/station.dart';
import '../core/constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final StationStatus status;
  final bool large;

  const StatusBadge({super.key, required this.status, this.large = false});

  @override
  Widget build(BuildContext context) {
    final (label, color, bg) = switch (status) {
      StationStatus.green  => ('Reported', AppColors.green, AppColors.greenBg),
      StationStatus.yellow => ('Pending Sync', AppColors.yellow, AppColors.yellowBg),
      StationStatus.red    => ('Missing', AppColors.red, AppColors.redBg),
    };

    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: large ? 14 : 10, vertical: large ? 6 : 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: large ? 10 : 8,
            height: large ? 10 : 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: large ? 6 : 5),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: large ? 13 : 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// Dot-only badge for map markers
class StatusDot extends StatelessWidget {
  final StationStatus status;
  final double size;
  const StatusDot({super.key, required this.status, this.size = 12});

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      StationStatus.green  => AppColors.green,
      StationStatus.yellow => AppColors.yellow,
      StationStatus.red    => AppColors.red,
    };
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        color: color, shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius: 6, spreadRadius: 1)],
      ),
    );
  }
}
