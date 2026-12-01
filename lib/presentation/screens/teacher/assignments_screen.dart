import 'package:flutter/material.dart';
import 'package:educonnect/data/app_state.dart';
import 'package:educonnect/presentation/screens/home_shell.dart';
import 'package:educonnect/presentation/widgets/common.dart';

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  final title = TextEditingController();
  final description = TextEditingController();
  final resource = TextEditingController();
  DateTime dueDate = DateTime.now().add(const Duration(days: 3));

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.currentUser!;
    final items = app.assignmentsForUser(user);

    return AppScaffold(
      title: 'تکالیف',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'ثبت تکلیف جدید',
            child: Column(
              children: [
                TextField(controller: title, decoration: const InputDecoration(labelText: 'عنوان تکلیف')),
                const SizedBox(height: 12),
                TextField(
                  controller: description,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'توضیحات'),
                ),
                const SizedBox(height: 12),
                TextField(controller: resource, decoration: const InputDecoration(labelText: 'لینک منبع آموزشی')),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.event),
                  label: Text('مهلت: ${dueDate.toLocal()}'.split('.')[0]),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: dueDate,
                      firstDate: DateTime.now().subtract(const Duration(days: 1)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) setState(() => dueDate = picked);
                  },
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    if (title.text.trim().isEmpty) return;
                    app.createAssignment(
                      classId: user.classIds.first,
                      title: title.text.trim(),
                      description: description.text.trim(),
                      dueDate: dueDate,
                      resourceUrl: resource.text.trim(),
                    );
                    title.clear();
                    description.clear();
                    resource.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('تکلیف ثبت و اعلان ارسال شد.')),
                    );
                  },
                  child: const Text('ثبت و اعلان به کلاس'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (items.isEmpty) const EmptyState('تکلیفی ثبت نشده است.')
          else ...items.map((a) => Card(
            child: ListTile(
              title: Text(a.title),
              subtitle: Text('مهلت: ${a.dueDate.toLocal()}'.split('.')[0]),
              trailing: Text('${a.submissions.length} پاسخ'),
            ),
          )),
        ],
      ),
    );
  }
}
