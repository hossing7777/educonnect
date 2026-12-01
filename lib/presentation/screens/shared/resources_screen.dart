import 'package:flutter/material.dart';
import 'package:educonnect/data/app_state.dart';
import 'package:educonnect/presentation/screens/home_shell.dart';
import 'package:educonnect/presentation/widgets/common.dart';

class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.currentUser!;
    final assignments = app.assignmentsForUser(user)
        .where((a) => a.resourceUrl.isNotEmpty).toList();

    return AppScaffold(
      title: 'منابع آموزشی',
      body: assignments.isEmpty
          ? const EmptyState('منبعی اضافه نشده است.')
          : ListView(
              padding: const EdgeInsets.all(16),
              children: assignments.map((a) => Card(
                child: ListTile(
                  leading: const Icon(Icons.description),
                  title: Text(a.title),
                  subtitle: Text(a.resourceUrl),
                  trailing: const Icon(Icons.open_in_new),
                ),
              )).toList(),
            ),
    );
  }
}
