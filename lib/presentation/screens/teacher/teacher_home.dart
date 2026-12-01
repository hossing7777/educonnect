import 'package:flutter/material.dart';
import 'package:educonnect/data/app_state.dart';
import 'package:educonnect/presentation/screens/home_shell.dart';
import 'package:educonnect/presentation/screens/teacher/assignments_screen.dart';
import 'package:educonnect/presentation/screens/teacher/attendance_screen.dart';
import 'package:educonnect/presentation/screens/teacher/grades_screen.dart';
import 'package:educonnect/presentation/screens/teacher/announcements_screen.dart';
import 'package:educonnect/presentation/screens/shared/messages_screen.dart';
import 'package:educonnect/presentation/screens/shared/profile_screen.dart';
import 'package:educonnect/presentation/screens/shared/calendar_screen.dart';
import 'package:educonnect/presentation/widgets/common.dart';

class TeacherHome extends StatelessWidget {
  const TeacherHome({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.currentUser!;
    final assignments = app.assignmentsForUser(user);
    final grades = app.gradesForUser(user);
    final attendance = app.attendanceForUser(user);

    return AppScaffold(
      title: 'پنل معلم',
      actions: [
        IconButton(
          icon: const Icon(Icons.calendar_month),
          tooltip: 'تقویم',
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CalendarScreen())),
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
          Text('خوش آمدید، ${user.name}', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          SectionCard(
            title: 'تکالیف',
            child: Text('${assignments.length} تکلیف ثبت شده است'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AssignmentsScreen())),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'حضور و غیاب',
            child: Text('${attendance.length} ثبت حضور انجام شده است'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AttendanceScreen())),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'نمرات',
            child: Text('${grades.length} نمره ثبت شده است'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GradesScreen())),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'اطلاعیه‌ها',
            child: const Text('ارسال اطلاعیه به کلاس، دانش‌آموزان یا والدین'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AnnouncementsScreen())),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'پیام‌ها',
            child: const Text('ارتباط با دانش‌آموزان و والدین'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessagesScreen())),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AssignmentsScreen())),
        icon: const Icon(Icons.add),
        label: const Text('تکلیف جدید'),
      ),
    );
  }
}
