import 'package:flutter/material.dart';

import '../../../core/models/user_model.dart';
import 'animated_section.dart';
import 'info_card.dart';
import 'info_row.dart';

class LoginSection extends StatelessWidget {
  final UserModel user;

  const LoginSection({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return AnimatedSection(
      delay: const Duration(milliseconds: 500),
      child: InfoCard(
        title: 'Informações de Login',
        icon: Icons.login,
        children: [
          InfoRow(label: 'UUID', value: user.login.uuid),
          InfoRow(label: 'Username', value: user.login.username),
          InfoRow(label: 'Senha', value: user.login.password),
          InfoRow(label: 'Salt', value: user.login.salt),
          InfoRow(label: 'MD5', value: user.login.md5),
          InfoRow(label: 'SHA1', value: user.login.sha1),
          InfoRow(label: 'SHA256', value: user.login.sha256),
        ],
      ),
    );
  }
}
