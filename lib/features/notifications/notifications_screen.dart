import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../components/app_bar/wavy_app_bar.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: WavyAppBar(
        title: 'Notificações',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: () {},
              child: Text(
                'Limpar tudo',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        children: [
          _buildNotification(
            icon: Icons.person_add,
            title: 'Novo seguidor',
            description: 'Maria começou a seguir você',
            time: '2 min',
            image: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
          ),
          _buildNotification(
            icon: Icons.favorite,
            title: 'Curtiu sua música',
            description: 'João está curtindo a mesma música que você',
            time: '15 min',
            image: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
            color: AppColors.error,
          ),
          _buildNotification(
            icon: Icons.music_note,
            title: 'Nova música',
            description: 'Ana está ouvindo uma nova música perto de você',
            time: '1h',
            image: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150',
            color: AppColors.primary,
          ),
          _buildNotification(
            icon: Icons.place,
            title: 'Novo local',
            description: 'Encontramos novas pessoas ouvindo música perto de você',
            time: '2h',
          ),
        ],
      ),
    );
  }

  Widget _buildNotification({
    required IconData icon,
    required String title,
    required String description,
    required String time,
    String? image,
    Color? color,
  }) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Ícone ou imagem
            if (image != null)
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: NetworkImage(image),
                    fit: BoxFit.cover,
                  ),
                ),
              )
            else
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: (color ?? AppColors.primary).withAlpha((0.1 * 255).round()),
                ),
                child: Icon(
                  icon,
                  color: color ?? AppColors.primary,
                  size: 24,
                ),
              ),
            const SizedBox(width: 16),
            // Conteúdo
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.textLight,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Tempo
            Text(
              time,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textLight,
              ),
            ),
          ],
        ),
      ),
    );
  }
} 