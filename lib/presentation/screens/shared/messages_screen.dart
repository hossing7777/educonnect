import 'package:flutter/material.dart';
import 'package:educonnect/data/app_state.dart';
import 'package:educonnect/data/models.dart';
import 'package:educonnect/presentation/screens/home_shell.dart';
import 'package:educonnect/presentation/widgets/common.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.currentUser!;
    final threads = app.threadsForUser(user);

    return AppScaffold(
      title: 'پیام‌ها',
      body: threads.isEmpty
          ? const EmptyState('گفتگویی وجود ندارد.')
          : ListView(
              padding: const EdgeInsets.all(16),
              children: threads
                  .map((t) => Card(
                        child: ListTile(
                          title: Text(t.title),
                          subtitle: Text('گفتگوی گروهی یا خصوصی را باز کنید'),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ChatScreen(threadId: t.id)),
                          ),
                        ),
                      ))
                  .toList(),
            ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final String threadId;
  const ChatScreen({super.key, required this.threadId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.currentUser!;
    final messages = app.messagesInThread(widget.threadId);

    return AppScaffold(
      title: 'گفتگو',
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const EmptyState('پیامی وجود ندارد.')
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final m = messages[index];
                      final mine = m.senderId == user.id;
                      return Align(
                        alignment: mine ? Alignment.centerLeft : Alignment.centerRight,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.all(12),
                          constraints: const BoxConstraints(maxWidth: 280),
                          decoration: BoxDecoration(
                            color: mine ? Colors.blue.shade100 : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(m.text),
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: const InputDecoration(hintText: 'پیام خود را بنویسید...'),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () {
                    app.sendMessage(widget.threadId, controller.text);
                    controller.clear();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
