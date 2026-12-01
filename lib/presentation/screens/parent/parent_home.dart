import 'package:flutter/material.dart';
import 'package:educonnect/data/app_state.dart';
import 'package:educonnect/data/models.dart';
import 'package:educonnect/presentation/screens/home_shell.dart';
import 'package:educonnect/presentation/screens/student/progress_screen.dart';
import 'package:educonnect/presentation/screens/shared/messages_screen.dart';
import 'package:educonnect/presentation/screens/shared/profile_screen.dart';
import 'package:educonnect/presentation/screens/shared/calendar_screen.dart';
import 'package:educonnect/presentation/widgets/common.dart';

class ParentHome extends StatelessWidget {
  const ParentHome({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.currentUser!;
    final child = app.userById(user.childIds.first);
    final assignments = app.assignmentsForUser(user);
    final announcements = app.announcementsForUser(user);

    return AppScaffold(
      title: 'پنل والدین',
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
          Text('وضعیت ${child?.name ?? 'فرزند'}', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 16),
          SectionCard(
            title: 'تکالیف',
            child: Text('${assignments.length} تکلیف فعال'),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'نمرات و حضور',
            child: const Text('مشاهدهٔ وضعیت تحصیلی فرزند'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProgressScreen())),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'اطلاعیه‌ها',
            child: announcements.isEmpty
                ? const EmptyState('اطلاعیه‌ای وجود ندارد.')
                : Column(
                    children: announcements.map((a) => ListTile(
                      title: Text(a.title),
                      subtitle: Text(a.body),
                    )).toList(),
                  ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'ارتباط با معلم',
            child: const Text('ارسال پیام به معلم'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MessagesScreen())),
          ),
        ],
      ),
    );
  }
}
