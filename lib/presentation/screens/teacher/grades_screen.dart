import 'package:flutter/material.dart';
import 'package:educonnect/data/app_state.dart';
import 'package:educonnect/data/models.dart';
import 'package:educonnect/presentation/screens/home_shell.dart';
import 'package:educonnect/presentation/widgets/common.dart';

class GradesScreen extends StatefulWidget {
  const GradesScreen({super.key});

  @override
  State<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends State<GradesScreen> {
  final subject = TextEditingController(text: 'ریاضی');
  final score = TextEditingController(text: '18');
  final maxScore = TextEditingController(text: '20');
  String? selectedStudent;

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.currentUser!;
    final schoolClass = app.classById(user.classIds.first);
    final students = schoolClass.studentIds
        .map(app.userById)
        .whereType<AppUser>()
        .toList();
    final grades = app.gradesForUser(user);

    return AppScaffold(
      title: 'نمرات',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'ثبت نمره',
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedStudent,
                  decoration: const InputDecoration(labelText: 'دانش‌آموز'),
                  items: <DropdownMenuItem<String>>[
                    for (final student in students)
                      DropdownMenuItem<String>(
                        value: student.id,
                        child: Text(student.name),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => selectedStudent = value),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: subject,
                  decoration: const InputDecoration(labelText: 'درس'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: score,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'نمره'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: maxScore,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'نمرهٔ کل'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    if (selectedStudent == null) return;
                    app.addGrade(
                      classId: schoolClass.id,
                      studentId: selectedStudent!,
                      subject: subject.text.trim(),
                      score: double.tryParse(score.text) ?? 0,
                      maxScore: double.tryParse(maxScore.text) ?? 20,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('نمره ثبت و اعلان ارسال شد.')),
                    );
                  },
                  child: const Text('ثبت نمره'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (grades.isEmpty)
            const EmptyState('نمره‌ای ثبت نشده است.')
          else
            ...grades.map((g) {
              final student = app.userById(g.studentId);
              return Card(
                child: ListTile(
                  title: Text('${student?.name ?? ''} - ${g.subject}'),
                  subtitle: Text('${g.score} از ${g.maxScore}'),
                  trailing: Text('${g.percent.toStringAsFixed(0)}%'),
                ),
              );
            }),
        ],
      ),
    );
  }
}
