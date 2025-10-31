import 'package:flutter/material.dart';

class AnimatedProfileImage extends StatefulWidget {
  final String imageUrl;
  final double radius;
  final Widget? fallback;

  const AnimatedProfileImage({
    super.key,
    required this.imageUrl,
    this.radius = 70,
    this.fallback,
  });

  @override
  State<AnimatedProfileImage> createState() => _AnimatedProfileImageState();
}

class _AnimatedProfileImageState extends State<AnimatedProfileImage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Transform.rotate(
            angle: _rotationAnimation.value * 0.1,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(10),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: CircleAvatar(
                backgroundImage: NetworkImage(widget.imageUrl),
                radius: widget.radius,
                onBackgroundImageError: (exception, stackTrace) {
                  // Em caso de erro ao carregar a imagem
                },
                child: widget.imageUrl.isEmpty
                    ? widget.fallback ?? Icon(Icons.person, size: widget.radius)
                    : null,
              ),
            ),
          ),
        );
      },
    );
  }
}
