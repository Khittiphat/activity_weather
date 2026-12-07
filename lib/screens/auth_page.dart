import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.auth});

  final GoTrueClient auth;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isSubmitting = false;
  bool _hasError = false;
  String? _message;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool signUp}) async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _message = null;
    });

    String? message;
    var hasError = false;
    try {
      if (signUp) {
        final response = await widget.auth.signUp(
          email: email,
          password: password,
        );
        if (response.session == null) {
          message = 'ตรวจอีเมลเพื่อยืนยันบัญชี แล้วกลับมาเข้าสู่ระบบ';
        }
      } else {
        await widget.auth.signInWithPassword(email: email, password: password);
      }
    } on AuthException catch (error) {
      hasError = true;
      message = switch (error.code) {
        'invalid_credentials' => 'อีเมลหรือรหัสผ่านไม่ถูกต้อง',
        'email_not_confirmed' => 'กรุณายืนยันอีเมลก่อนเข้าสู่ระบบ',
        _ => error.message,
      };
    } on Exception {
      hasError = true;
      message = 'ติดต่อระบบไม่ได้ กรุณาลองอีกครั้ง';
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _hasError = hasError;
          _message = message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final message = _message;
    return Scaffold(
      appBar: AppBar(title: const Text('บันทึกกิจกรรม')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                TextFormField(
                  controller: _emailController,
                  readOnly: _isSubmitting,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'อีเมล',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final email = (value ?? '').trim();
                    if (email.isEmpty) return 'กรุณาใส่อีเมล';
                    if (!RegExp(r'^[^@\s]+@[^@\s]+$').hasMatch(email)) {
                      return 'กรุณาใส่อีเมลให้ถูกต้อง';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  readOnly: _isSubmitting,
                  obscureText: true,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: const InputDecoration(
                    labelText: 'รหัสผ่าน',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? 'กรุณาใส่รหัสผ่าน'
                      : null,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _isSubmitting
                      ? null
                      : () => _submit(signUp: false),
                  child: const Text('เข้าสู่ระบบ'),
                ),
                OutlinedButton(
                  onPressed: _isSubmitting ? null : () => _submit(signUp: true),
                  child: const Text('สมัครสมาชิก'),
                ),
                if (_isSubmitting) ...[
                  const SizedBox(height: 12),
                  const LinearProgressIndicator(
                    semanticsLabel: 'กำลังดำเนินการ',
                  ),
                ],
                if (message != null) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      message,
                      style: _hasError
                          ? TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            )
                          : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
