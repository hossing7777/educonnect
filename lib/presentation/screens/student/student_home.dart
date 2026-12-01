import 'package:flutter/material.dart';
import 'package:educonnect/data/app_state.dart';
import 'package:educonnect/presentation/screens/home_shell.dart';
import 'package:educonnect/presentation/screens/student/assignments_screen.dart';
import 'package:educonnect/presentation/screens/student/progress_screen.dart';
import 'package:educonnect/presentation/screens/shared/messages_screen.dart';
import 'package:educonnect/presentation/screens/shared/profile_screen.dart';
import 'package:educonnect/presentation/screens/shared/calendar_screen.dart';
import 'package:educonnect/presentation/screens/shared/resources_screen.dart';
import 'package:educonnect/presentation/widgets/common.dart';

class StudentHome extends StatelessWidget {
  const StudentHome({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.currentUser!;
    final assignments = app.assignmentsForUser(user);
    final grades = app.gradesForUser(user);
    final attendance = app.attendanceForUser(user);

    return AppScaffold(
      title: 'پنل دانش‌آموز',
      actions: [
        IconButton(
          icon: const Icon(Icons.calendar_month),
          tooltip: 'تقویم',
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CalendarScreen())),
        ),
        IconButton(
          icon: const Icon(Icons.folder_open),
          tooltip: 'منابع',
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ResourcesScreen())),
        ),
        IconButton(
          icon: const Icon(Icons.person),
          tooltip: 'پروفایل',
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('سلام ${user.name}!', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          SectionCard(
            title: 'تکالیف من',
            child: Text('${assignments.length} تکلیف فعال'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentAssignmentsScreen())),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'نمرات و حضور',
            child: Text('${grades.length} نمره و ${attendance.length} ثبت حضور'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProgressScreen())),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'منابع آموزشی',
            child: const Text('فایل‌ها و لینک‌های آموزشی'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ResourcesScreen())),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'پیام به معلم',
            child: const Text('ارسال سؤال یا دریافت بازخورد'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessagesScreen())),
          ),
        ],
      ),
    );
  }
}
