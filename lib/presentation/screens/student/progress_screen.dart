import 'package:flutter/material.dart';
import 'package:educonnect/data/app_state.dart';
import 'package:educonnect/data/models.dart';
import 'package:educonnect/presentation/screens/home_shell.dart';
import 'package:educonnect/presentation/widgets/common.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.currentUser!;
    final grades = app.gradesForUser(user);
    final attendance = app.attendanceForUser(user);

    return AppScaffold(
      title: 'وضعیت تحصیلی',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'نمرات',
            child: grades.isEmpty
                ? const EmptyState('نمره‌ای ثبت نشده است.')
                : Column(
                    children: grades.map((g) => ListTile(
                      title: Text(g.subject),
                      subtitle: Text('${g.score} از ${g.maxScore}'),
                      trailing: Text('${g.percent.toStringAsFixed(0)}%'),
                    )).toList(),
                  ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'حضور و غیاب',
            child: attendance.isEmpty
                ? const EmptyState('ثبتی وجود ندارد.')
                : Column(
                    children: attendance.map((a) => ListTile(
                      leading: Icon(
                        a.status == AttendanceStatus.present ? Icons.check_circle : Icons.cancel,
                        color: a.status == AttendanceStatus.present ? Colors.green : Colors.red,
                      ),
                      title: Text(attendanceLabel(a.status)),
                      subtitle: Text('${a.date.toLocal()}'.split('.')[0]),
                    )).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}
