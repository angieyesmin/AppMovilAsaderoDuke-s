import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../screens/profile/profile_screen.dart';

class AppBrandLogo extends StatelessWidget {
  const AppBrandLogo({super.key, this.size = 38});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.25),
      child: Image.asset(
        'assets/logo.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => SizedBox(
          width: size,
          height: size,
          child: const Icon(
            Icons.local_fire_department_rounded,
            color: Color(0xFF9F1D0B),
          ),
        ),
      ),
    );
  }
}

class AppProfileButton extends StatelessWidget {
  const AppProfileButton({
    required this.onPressed,
    this.profileImage,
    super.key,
  });

  final VoidCallback onPressed;
  final Uint8List? profileImage;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: const BoxDecoration(
        color: Color(0xFF9F1D0B),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(width: 38, height: 38),
        tooltip: 'Mi perfil',
        onPressed: onPressed,
        icon: profileImage == null
            ? const Icon(Icons.person, size: 18, color: Colors.white)
            : CircleAvatar(
                key: const ValueKey('home-profile-avatar'),
                radius: 17,
                backgroundImage: MemoryImage(profileImage!),
              ),
      ),
    );
  }
}

Future<void> openUserProfile(BuildContext context) async {
  if (!AuthService.sesionActiva) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Inicia sesión para consultar tu perfil.'),
        backgroundColor: Color(0xFF9F1D0B),
        behavior: SnackBarBehavior.floating,
      ),
    );
    return;
  }

  final correo = AuthService.usuario?['correo']?.toString();
  await Navigator.push<void>(
    context,
    MaterialPageRoute<void>(
      builder: (_) => ProfileScreen(initialEmail: correo),
    ),
  );
}
