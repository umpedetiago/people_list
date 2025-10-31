import 'package:flutter/material.dart';

import '../../../core/models/user_model.dart';
import 'animated_section.dart';
import 'info_card.dart';
import 'info_row.dart';

class LocationSection extends StatelessWidget {
  final UserModel user;

  const LocationSection({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return AnimatedSection(
      delay: const Duration(milliseconds: 300),
      child: InfoCard(
        title: 'Localização',
        icon: Icons.location_on,
        children: [
          InfoRow(
            label: 'Endereço',
            value:
                '${user.location.street.number} ${user.location.street.name}',
            isCopyable: true,
          ),
          InfoRow(label: 'Cidade', value: user.location.city),
          InfoRow(label: 'Estado', value: user.location.state),
          InfoRow(label: 'País', value: user.location.country),
          InfoRow(
            label: 'CEP',
            value: user.location.postcode,
            isCopyable: true,
          ),
          InfoRow(
            label: 'Latitude',
            value: user.location.coordinates.latitude,
            isCopyable: true,
          ),
          InfoRow(
            label: 'Longitude',
            value: user.location.coordinates.longitude,
            isCopyable: true,
          ),
          InfoRow(
            label: 'Fuso Horário',
            value: user.location.timezone.description,
          ),
          InfoRow(label: 'Offset', value: user.location.timezone.offset),
        ],
      ),
    );
  }
}
