import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/map_user.dart';
import '../../theme/colors.dart';

class MusicBubble extends StatelessWidget {
  final MapUser user;
  final VoidCallback? onTap;
  final bool isExpanded;

  const MusicBubble({
    super.key,
    required this.user,
    this.onTap,
    this.isExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: isExpanded ? 280 : 180,
          minHeight: 60,
        ),
        decoration: BoxDecoration(
          color: AppColors.primary.withAlpha((0.9 * 255).round()),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((0.1 * 255).round()),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Círculo de perfil
            Positioned(
              left: 8,
              top: 8,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  image: user.profileImage != null
                      ? DecorationImage(
                          image: NetworkImage(user.profileImage!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: user.profileImage == null
                    ? const Icon(Icons.person, color: AppColors.primary)
                    : null,
              ),
            ),
            // Informações da música
            Padding(
              padding: const EdgeInsets.only(left: 60),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  if (user.currentTrack != null) ...[
                    Text(
                      user.currentTrack!.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      user.currentTrack!.artist,
                      style: TextStyle(
                        color: Colors.white.withAlpha((0.8 * 255).round()),
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ] else
                    const Text(
                      'Não está ouvindo nada',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  if (isExpanded) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.emoji_emotions,
                          color: Colors.white.withAlpha((0.9 * 255).round()),
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          user.mood,
                          style: TextStyle(
                            color: Colors.white.withAlpha((0.9 * 255).round()),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ],
        ),
      ).animate(
        onPlay: (controller) => controller.repeat(),
      ).shimmer(
        duration: 2.seconds,
        color: Colors.white.withAlpha((0.1 * 255).round()),
      ),
    );
  }
} 