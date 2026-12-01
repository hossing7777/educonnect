import 'package:flutter/material.dart';
import 'package:educonnect/data/app_state.dart';
import 'package:educonnect/presentation/screens/home_shell.dart';
import 'package:educonnect/presentation/widgets/common.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  final title = TextEditingController();
  final body = TextEditingController();
  String audience = 'همه';

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.currentUser!;
    final items = app.announcementsForUser(user);

    return AppScaffold(
      title: 'اطلاعیه‌ها',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'ارسال اطلاعیه',
            child: Column(
              children: [
                TextField(controller: title, decoration: const InputDecoration(labelText: 'عنوان')),
                const SizedBox(height: 12),
                TextField(controller: body, maxLines: 4, decoration: const InputDecoration(labelText: 'متن اطلاعیه')),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: audience,
                  items: const ['همه', 'دانش‌آموزان', 'والدین']
                      .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                      .toList(),
                  onChanged: (value) => setState(() => audience = value ?? 'همه'),
                  decoration: const InputDecoration(labelText: 'گیرندگان'),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    if (title.text.trim().isEmpty || body.text.trim().isEmpty) return;
                    app.createAnnouncement(
                      classId: user.classIds.first,
                      title: title.text.trim(),
                      body: body.text.trim(),
                      audience: audience,
                    );
                    title.clear();
                    body.clear();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('اطلاعیه ارسال شد.')),
                    );
                  },
                  child: const Text('ارسال اطلاعیه'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (items.isEmpty) const EmptyState('اطلاعیه‌ای وجود ندارد.')
          else ...items.map((a) => Card(
            child: ListTile(
              title: Text(a.title),
              subtitle: Text(a.body),
              trailing: Chip(label: Text(a.audience)),
            ),
          )),
        ],
      ),
    );
  }
}
