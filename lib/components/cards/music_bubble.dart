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
    // Determina se é um post ou track atual
    final bool isPost = user.musicPost != null;
    final String title = isPost ? user.musicPost!.title : (user.currentTrack?.title ?? 'Unknown');
    final String artist = isPost ? user.musicPost!.artist : (user.currentTrack?.artist ?? 'Unknown Artist');
    final String streamingService = isPost ? user.musicPost!.streamingService : (user.currentTrack?.streamingService ?? 'spotify');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Informações do usuário
          Row(
            children: [
              // Foto de perfil
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: user.profileImage != null
                      ? DecorationImage(
                          image: NetworkImage(user.profileImage!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              // Nome e música
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          user.name,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        // Indicador de post se for um post musical
                        if (isPost) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha((0.2 * 255).round()),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Text(
                              _getPostTypeLabel(user.musicPost!.postType),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
              // Serviço de streaming
              _buildStreamingTag(streamingService),
            ],
          ),
          const SizedBox(height: 16),
          // Artista e mood
          Row(
            children: [
              // Artista
              Text(
                artist,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? AppColors.textLight 
                      : AppColors.lightTextLight,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? AppColors.textLight 
                      : AppColors.lightTextLight,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              // Mood
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  user.mood,
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getPostTypeLabel(String postType) {
    switch (postType) {
      case 'new_release':
        return 'NEW';
      case 'recommendation':
        return 'REC';
      case 'throwback':
        return 'TBT';
      default:
        return 'POST';
    }
  }

  Widget _buildStreamingTag(String service) {
    Color color;
    switch (service.toLowerCase()) {
      case 'spotify':
        color = AppColors.spotify;
        break;
      case 'apple music':
        color = AppColors.appleMusic;
        break;
      case 'youtube':
        color = AppColors.youtube;
        break;
      default:
        color = AppColors.primary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: color.withAlpha((0.1 * 255).round()),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        service,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
} 