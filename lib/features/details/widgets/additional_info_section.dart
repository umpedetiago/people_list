import 'package:flutter/material.dart';

import '../../../core/models/user_model.dart';
import 'animated_section.dart';
import 'info_card.dart';
import 'info_row.dart';

class AdditionalInfoSection extends StatelessWidget {
  final UserModel user;

  const AdditionalInfoSection({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return AnimatedSection(
      delay: const Duration(milliseconds: 600),
      child: InfoCard(
        title: 'Informações Adicionais',
        icon: Icons.info,
        children: [
          InfoRow(label: 'ID Name', value: user.id.name),
          InfoRow(label: 'ID Value', value: user.id.value ?? 'N/A'),
        ],
      ),
    );
  }
}
