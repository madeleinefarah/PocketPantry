import 'package:flutter/material.dart';
import '../utils/pantry_rules.dart';
import '../utils/presentation.dart';

class StatusBadge extends StatelessWidget {
  final ExpiryStatus status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: statusBackground(status),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(statusLabel(status),
          style: TextStyle(
            color: statusColor(status), fontWeight: FontWeight.w700,
          )),
    );
  }
}
