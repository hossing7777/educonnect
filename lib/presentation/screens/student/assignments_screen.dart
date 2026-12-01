import 'package:flutter/material.dart';
import 'package:educonnect/data/app_state.dart';
import 'package:educonnect/presentation/screens/home_shell.dart';
import 'package:educonnect/presentation/widgets/common.dart';

class StudentAssignmentsScreen extends StatefulWidget {
  const StudentAssignmentsScreen({super.key});

  @override
  State<StudentAssignmentsScreen> createState() => _StudentAssignmentsScreenState();
}

class _StudentAssignmentsScreenState extends State<StudentAssignmentsScreen> {
  final answer = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.currentUser!;
    final items = app.assignmentsForUser(user);

    return AppScaffold(
      title: 'تکالیف من',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (items.isEmpty) const EmptyState('فعلاً تکلیفی ندارید.')
          else ...items.map((a) {
            final submitted = a.submissions.containsKey(user.id);
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(a.description),
                    const SizedBox(height: 8),
                    Text('مهلت: ${a.dueDate.toLocal()}'.split('.')[0]),
                    if (a.resourceUrl.isNotEmpty)
                      Text('منبع: ${a.resourceUrl}', style: const TextStyle(color: Colors.blue)),
                    const SizedBox(height: 12),
                    TextField(
                      controller: answer,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'پاسخ خود را بنویسید'),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: submitted
                          ? null
                          : () {
                              app.submitAssignment(a.id, answer.text.trim());
                              answer.clear();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('پاسخ شما ارسال شد.')),
                              );
                            },
                      child: Text(submitted ? 'ارسال شده' : 'ارسال پاسخ'),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
