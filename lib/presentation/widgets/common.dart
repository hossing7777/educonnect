import 'package:flutter/material.dart';
import 'package:educonnect/data/app_state.dart';
import 'package:educonnect/data/models.dart';

class SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  final VoidCallback? onTap;

  const SectionCard({super.key, required this.title, required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String message;
  const EmptyState(this.message, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(child: Text(message, textAlign: TextAlign.center)),
    );
  }
}

class RoleBadge extends StatelessWidget {
  final UserRole role;
  const RoleBadge(this.role, {super.key});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(roleLabel(role)),
      visualDensity: VisualDensity.compact,
    );
  }
}

class NotificationsButton extends StatelessWidget {
  const NotificationsButton({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.currentUser!;
    final items = app.notificationsFor(user.id);
    return IconButton(
      tooltip: 'اعلان‌ها',
      icon: Badge(
        isLabelVisible: items.isNotEmpty,
        label: Text('${items.length}'),
        child: const Icon(Icons.notifications_outlined),
      ),
      onPressed: () => showModalBottomSheet(
        context: context,
        builder: (_) => _NotificationsSheet(items: items),
      ),
    );
  }
}

class _NotificationsSheet extends StatelessWidget {
  final List<AppNotification> items;
  const _NotificationsSheet({required this.items});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('اعلان‌ها', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          if (items.isEmpty) const EmptyState('اعلان جدیدی ندارید.')
          else ...items.map((n) => ListTile(
            leading: const Icon(Icons.notifications),
            title: Text(n.title),
            subtitle: Text(n.body),
            trailing: Text('${n.createdAt.hour}:${n.createdAt.minute.toString().padLeft(2, '0')}'),
          )),
        ],
      ),
    );
  }
}
