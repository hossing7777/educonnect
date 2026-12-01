import 'package:flutter/material.dart';
import 'package:educonnect/data/app_state.dart';
import 'package:educonnect/data/models.dart';
import 'package:educonnect/presentation/screens/home_shell.dart';
import 'package:educonnect/presentation/widgets/common.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.currentUser!;

    return AppScaffold(
      title: 'پروفایل',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'اطلاعات کاربر',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(user.name),
                  subtitle: Text(user.email),
                ),
                ListTile(
                  leading: const Icon(Icons.badge),
                  title: const Text('نقش کاربری'),
                  trailing: RoleBadge(user.role),
                ),
                if (user.role == UserRole.parent)
                  ListTile(
                    leading: const Icon(Icons.family_restroom),
                    title: const Text('فرزندان'),
                    subtitle: Text(user.childIds.map((id) => app.userById(id)?.name ?? id).join('، ')),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'اعلان‌ها',
            child: const Text('برای دریافت اعلان‌های سیستمی، Firebase را پیکربندی کنید.'),
          ),
        ],
      ),
    );
  }
}
