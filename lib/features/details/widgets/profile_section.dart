import 'package:flutter/material.dart';

import '../../../core/models/user_model.dart';
import 'animated_profile_image.dart';
import 'animated_section.dart';

class ProfileSection extends StatelessWidget {
  final UserModel user;

  const ProfileSection({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return AnimatedSection(
      delay: const Duration(milliseconds: 100),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _buildProfileImage(),
              const SizedBox(height: 20),
              _buildNameAndEmail(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileImage() {
    return AnimatedProfileImage(
      imageUrl: user.picture.large,
      radius: 70,
      fallback: const Icon(Icons.person, size: 70),
    );
  }

  Widget _buildNameAndEmail() {
    return Column(
      children: [
        Text(
          user.fullName,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          user.email,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey[600],
            fontWeight: FontWeight.w400,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
