import 'package:flutter/material.dart';
import 'package:educonnect/data/app_state.dart';
import 'package:educonnect/data/models.dart';
import 'package:educonnect/presentation/screens/home_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController(text: 'teacher@edu.ir');
  final password = TextEditingController(text: '123456');
  String error = '';

  @override
  Widget build(BuildContext context) {
    final app = AppStateScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(Icons.school, size: 72, color: Color(0xFF2563EB)),
                const SizedBox(height: 12),
                Text('EduConnect', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                const Text('اتصال معلم، دانش‌آموز و والدین'),
                const SizedBox(height: 32),
                TextField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'ایمیل'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: password,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'رمز عبور'),
                ),
                const SizedBox(height: 16),
                if (error.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(error, style: const TextStyle(color: Colors.red)),
                  ),
                FilledButton(
                  onPressed: () {
                    if (app.login(email.text.trim(), password.text)) {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => const HomeShell()),
                      );
                    } else {
                      setState(() => error = 'ایمیل یا رمز عبور نامعتبر است.');
                    }
                  },
                  child: const Text('ورود'),
                ),
                const SizedBox(height: 24),
                const Text('حساب‌های نمایشی:', style: TextStyle(fontWeight: FontWeight.bold)),
                const Text('teacher@edu.ir\nstudent@edu.ir\nparent@edu.ir'),
                const Text('رمز عبور: 123456'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
