import 'package:flutter/material.dart';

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
        backgroundColor: Colors.white.withOpacity(0.7),
        child: Icon(Icons.circle, color: color, size: 12),
      ),
      label: Text(
        label,
        style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface),
      ),
      backgroundColor: color.withOpacity(0.15),
      shape: StadiumBorder(side: BorderSide(color: color.withOpacity(0.3))),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }
}