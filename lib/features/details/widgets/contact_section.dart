import 'package:flutter/material.dart';

import '../../../core/models/user_model.dart';
import 'animated_section.dart';
import 'info_card.dart';
import 'info_row.dart';

class ContactSection extends StatelessWidget {
  final UserModel user;

  const ContactSection({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return AnimatedSection(
      delay: const Duration(milliseconds: 400),
      child: InfoCard(
        title: 'Contato',
        icon: Icons.contact_phone,
        children: [
          InfoRow(label: 'Telefone', value: user.phone, isCopyable: true),
          InfoRow(label: 'Celular', value: user.cell, isCopyable: true),
          InfoRow(label: 'Email', value: user.email, isCopyable: true),
        ],
      ),
    );
  }
}
