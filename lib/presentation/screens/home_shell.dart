import 'package:flutter/material.dart';
import 'package:educonnect/data/app_state.dart';
import 'package:educonnect/data/models.dart';
import 'package:educonnect/presentation/widgets/common.dart';
import 'package:educonnect/presentation/screens/teacher/teacher_home.dart';
import 'package:educonnect/presentation/screens/student/student_home.dart';
import 'package:educonnect/presentation/screens/parent/parent_home.dart';
import 'package:educonnect/presentation/screens/login_screen.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    final user = app.currentUser!;

    switch (user.role) {
      case UserRole.teacher:
        return const TeacherHome();
      case UserRole.student:
        return const StudentHome();
      case UserRole.parent:
        return const ParentHome();
      case UserRole.school:
        return const TeacherHome();
    }
  }
}

class AppScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget> actions;
  final Widget? floatingActionButton;

  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          NotificationsButton(),
          IconButton(
            tooltip: 'خروج',
            icon: const Icon(Icons.logout),
            onPressed: () {
              final app = AppStateScope.of(context);
              app.logout();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
          ...actions,
        ],
      ),
      floatingActionButton: floatingActionButton,
      body: SafeArea(child: body),
    );
  }
}
