// lib/core/shared/widgets/status_indicator.dart

import 'package:flutter/material.dart';

/// A reusable widget to display a status with a colored dot and a label.
/// It is now generic and can be used for any status type (Leave, Health, etc.).
class StatusIndicator extends StatelessWidget {
  final String label;
  final Color color;

  const StatusIndicator({
    super.key,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: CircleAvatar(
        backgroundColor: Colors.white,
        child: Icon(Icons.circle, color: color, size: 12),
      ),
      label: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black54),
      ),
      backgroundColor: color.withOpacity(0.15),
      shape: StadiumBorder(side: BorderSide(color: color.withOpacity(0.3))),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }
}