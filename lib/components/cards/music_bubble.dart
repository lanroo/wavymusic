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
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: GestureDetector(
        key: ValueKey(isExpanded),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withAlpha((0.1 * 255).round()),
                blurRadius: 20,
                spreadRadius: 5,
              ),
              BoxShadow(
                color: Colors.black.withAlpha((0.1 * 255).round()),
                blurRadius: 10,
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
                  Hero(
                    tag: 'profile_${user.id}',
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withAlpha((0.1 * 255).round()),
                        image: user.profileImage != null
                            ? DecorationImage(
                                image: NetworkImage(user.profileImage!),
                                fit: BoxFit.cover,
                              )
                            : null,
                        border: Border.all(
                          color: AppColors.primary.withAlpha((0.2 * 255).round()),
                          width: 3,
                        ),
                      ),
                      child: user.profileImage == null
                          ? const Icon(
                              Icons.person,
                              color: AppColors.primary,
                              size: 30,
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Nome e música
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.currentTrack.title,
                          style: TextStyle(
                            color: Colors.black.withAlpha((0.6 * 255).round()),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Ícone do serviço de streaming
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withAlpha((0.1 * 255).round()),
                          AppColors.secondary.withAlpha((0.1 * 255).round()),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(12),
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
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 16),
                Row(
                  children: [
                    // Capa do álbum
                    Hero(
                      tag: 'album_${user.id}',
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: AppColors.primary.withAlpha((0.1 * 255).round()),
                          image: user.currentTrack.albumArt != null
                              ? DecorationImage(
                                  image: NetworkImage(user.currentTrack.albumArt!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withAlpha((0.2 * 255).round()),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: user.currentTrack.albumArt == null
                            ? const Icon(
                                Icons.music_note,
                                color: AppColors.primary,
                                size: 40,
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Detalhes da música
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.currentTrack.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.currentTrack.artist,
                            style: TextStyle(
                              color: Colors.black.withAlpha((0.6 * 255).round()),
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primary,
                                  AppColors.secondary,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              user.mood,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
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
      ),
    );
  }
} 