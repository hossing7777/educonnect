import 'package:flutter/material.dart';
import 'package:educonnect/data/app_state.dart';
import 'package:educonnect/data/models.dart';
import 'package:educonnect/presentation/screens/home_shell.dart';
import 'package:educonnect/presentation/widgets/common.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final statuses = <String, AttendanceStatus>{};

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.currentUser!;
    final schoolClass = app.classById(user.classIds.first);
    final students = schoolClass.studentIds.map(app.userById).whereType<AppUser>().toList();

    return AppScaffold(
      title: 'حضور و غیاب',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: schoolClass.name,
            child: Column(
              children: students.map((student) {
                final selected = statuses[student.id] ?? AttendanceStatus.present;
                return ListTile(
                  title: Text(student.name),
                  trailing: SegmentedButton<AttendanceStatus>(
                    segments: const [
                      ButtonSegment(value: AttendanceStatus.present, label: Text('حاضر')),
                      ButtonSegment(value: AttendanceStatus.absent, label: Text('غایب')),
                      ButtonSegment(value: AttendanceStatus.late, label: Text('تأخیر')),
                    ],
                    selected: {selected},
                    onSelectionChanged: (value) => setState(() => statuses[student.id] = value.first),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              for (final student in students) {
                app.saveAttendance(
                  classId: schoolClass.id,
                  studentId: student.id,
                  status: statuses[student.id] ?? AttendanceStatus.present,
                );
              }
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('حضور و غیاب ثبت شد.')),
              );
            },
            child: const Text('ثبت حضور و غیاب'),
          ),
        ],
      ),
    );
  }
}
