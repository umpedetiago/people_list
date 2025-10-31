import 'package:flutter/material.dart';

import '../../../core/models/user_model.dart';
import 'animated_section.dart';
import 'info_card.dart';
import 'info_row.dart';

class PersonalInfoSection extends StatelessWidget {
  final UserModel user;

  const PersonalInfoSection({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return AnimatedSection(
      delay: const Duration(milliseconds: 200),
      child: InfoCard(
        title: 'Informações Pessoais',
        icon: Icons.person,
        children: [
          InfoRow(label: 'Gênero', value: _formatGender(user.gender)),
          InfoRow(label: 'Título', value: user.name.title),
          InfoRow(label: 'Nome', value: user.name.first),
          InfoRow(label: 'Sobrenome', value: user.name.last),
          InfoRow(
            label: 'Data de Nascimento',
            value: _formatDate(user.dob.date),
          ),
          InfoRow(label: 'Idade', value: '${user.dob.age} anos'),
          InfoRow(
            label: 'Data de Registro',
            value: _formatDate(user.registered.date),
          ),
          InfoRow(label: 'Nacionalidade', value: user.nat),
        ],
      ),
    );
  }

  String _formatGender(String gender) {
    switch (gender.toLowerCase()) {
      case 'male':
        return 'Masculino';
      case 'female':
        return 'Feminino';
      default:
        return gender;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
