import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/data_provider.dart';

class ActivityLogScreen extends StatelessWidget {
  const ActivityLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Activity Log')),
      body: Consumer<DataProvider>(
        builder: (context, data, child) {
          final activities = data.activities;

          if (activities.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 64, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    'No recent activity.',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: activities.length,
            itemBuilder: (context, index) {
              final activity = activities[index];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getColorForModule(
                    activity.affectedModule,
                  ).withValues(alpha: 0.1),
                  child: Icon(
                    _getIconForModule(activity.affectedModule),
                    color: _getColorForModule(activity.affectedModule),
                    size: 20,
                  ),
                ),
                title: Text(activity.description),
                subtitle: Text(
                  DateFormat('MMM d, h:mm a').format(activity.timestamp),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getColorForModule(String module) {
    switch (module) {
      case 'Contact':
        return Colors.blue;
      case 'Event':
        return Colors.orange;
      case 'Wishlist':
        return Colors.pink;
      case 'Budget':
        return Colors.green;
      case 'Profile':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getIconForModule(String module) {
    switch (module) {
      case 'Contact':
        return Icons.person;
      case 'Event':
        return Icons.event;
      case 'Wishlist':
        return Icons.card_giftcard;
      case 'Budget':
        return Icons.attach_money;
      case 'Profile':
        return Icons.account_circle;
      default:
        return Icons.info_outline;
    }
  }
}
