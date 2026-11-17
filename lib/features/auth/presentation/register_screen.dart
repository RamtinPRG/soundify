import 'package:material_ui/material_ui.dart';

import 'auth_form.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AuthForm(isRegister: true);
  }
}
