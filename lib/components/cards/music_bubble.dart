import 'package:flutter/material.dart';
import '../../models/map_user.dart';
import '../../theme/colors.dart';

class MusicBubble extends StatelessWidget {
  final MapUser user;
  final bool isExpanded;
  final VoidCallback onTap;

  const MusicBubble({
    super.key,
    required this.user,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((0.1 * 255).round()),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                // Foto de perfil
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary.withAlpha((0.1 * 255).round()),
                    image: user.profileImage != null
                        ? DecorationImage(
                            image: NetworkImage(user.profileImage!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: user.profileImage == null
                      ? const Icon(
                          Icons.person,
                          color: AppColors.primary,
                        )
                      : null,
                ),
                const SizedBox(width: 12),
                // Nome e música
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        user.currentTrack.title,
                        style: TextStyle(
                          color: Colors.black.withAlpha((0.6 * 255).round()),
                        ),
                      ),
                    ],
                  ),
                ),
                // Ícone do serviço de streaming
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha((0.1 * 255).round()),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    user.currentTrack.streamingService,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (isExpanded) ...[
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
              Row(
                children: [
                  // Capa do álbum
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: AppColors.primary.withAlpha((0.1 * 255).round()),
                      image: user.currentTrack.albumArt != null
                          ? DecorationImage(
                              image: NetworkImage(user.currentTrack.albumArt!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: user.currentTrack.albumArt == null
                        ? const Icon(
                            Icons.music_note,
                            color: AppColors.primary,
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  // Detalhes da música
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.currentTrack.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.currentTrack.artist,
                          style: TextStyle(
                            color: Colors.black.withAlpha((0.6 * 255).round()),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user.mood,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
} 