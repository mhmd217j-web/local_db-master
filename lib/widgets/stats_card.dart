import 'package:flutter/material.dart';
import 'package:get/get.dart';

class StatsCard extends StatelessWidget {
  final int allCount;
  final int completedCount;
  final int pendingCount;

  const StatsCard({
    Key? key,
    required this.allCount,
    required this.completedCount,
    required this.pendingCount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStatItem(
            context,
            'all'.tr,
            allCount.toString(),
            Colors.blue,
            Icons.list_alt,
          ),
          _buildDivider(),
          _buildStatItem(
            context,
            'completed_tasks'.tr,
            completedCount.toString(),
            Colors.green,
            Icons.check_circle,
          ),
          _buildDivider(),
          _buildStatItem(
            context,
            'pending_tasks'.tr,
            pendingCount.toString(),
            Colors.orange,
            Icons.pending,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String count,
    Color color,
    IconData icon,
  ) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            count,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).textTheme.bodySmall?.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(height: 60, width: 1, color: Colors.grey.withOpacity(0.3));
  }
}
