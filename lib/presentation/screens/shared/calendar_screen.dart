import 'package:flutter/material.dart';
import 'package:educonnect/data/app_state.dart';
import 'package:educonnect/presentation/screens/home_shell.dart';
import 'package:educonnect/presentation/widgets/common.dart';
import 'package:intl/intl.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.currentUser!;
    final assignments = app.assignmentsForUser(user)
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    final formatter = DateFormat('yyyy/MM/dd');

    return AppScaffold(
      title: 'تقویم تکالیف',
      body: assignments.isEmpty
          ? const EmptyState('تکلیفی برای نمایش وجود ندارد.')
          : ListView(
              padding: const EdgeInsets.all(16),
              children: assignments.map((a) {
                final overdue = a.dueDate.isBefore(DateTime.now());
                return Card(
                  child: ListTile(
                    leading: Icon(
                      overdue ? Icons.warning_amber : Icons.event_available,
                      color: overdue ? Colors.orange : Colors.green,
                    ),
                    title: Text(a.title),
                    subtitle: Text('مهلت: ${formatter.format(a.dueDate)}'),
                  ),
                );
              }).toList(),
            ),
    );
  }
}
