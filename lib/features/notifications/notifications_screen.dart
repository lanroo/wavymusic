import 'package:flutter/material.dart';
import '../../services/notification_service.dart';
import '../../theme/colors.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _initService();
  }

  Future<void> _initService() async {
    await _notificationService.init();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header com botão de voltar e título
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Notificações',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final scaffoldMessenger = ScaffoldMessenger.of(context);
                      final navigator = Navigator.of(context);
                      
                      // Mostra loading
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => Center(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircularProgressIndicator(
                                  color: AppColors.primary,
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'Limpando notificações...',
                                  style: TextStyle(
                                    color: AppColors.text,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );

                      try {
                        await _notificationService.clearNotifications();
                        if (mounted) {
                          navigator.pop(); // Fecha o loading
                          setState(() {}); // Atualiza a lista
                        }
                      } catch (e) {
                        if (mounted) {
                          navigator.pop(); // Fecha o loading
                          scaffoldMessenger.showSnackBar(
                            const SnackBar(
                              content: Text('Erro ao limpar notificações. Tente novamente.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                    child: const Text(
                      'Limpar tudo',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Lista de notificações
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildNotification(
                    image: 'https://randomuser.me/api/portraits/women/79.jpg',
                    title: 'Novo seguidor',
                    message: 'Maria começou a seguir você',
                    time: '2 min',
                    type: NotificationType.follow,
                    userId: '1',
                  ),
                  _buildNotification(
                    image: 'https://randomuser.me/api/portraits/men/32.jpg',
                    title: 'Curtiu sua música',
                    message: 'João está curtindo a mesma música que você',
                    time: '15 min',
                    type: NotificationType.like,
                    userId: '2',
                  ),
                  _buildNotification(
                    image: 'https://randomuser.me/api/portraits/women/44.jpg',
                    title: 'Nova música',
                    message: 'Ana está ouvindo uma nova música perto de você',
                    time: '1h',
                    type: NotificationType.music,
                    userId: '3',
                  ),
                  _buildNotification(
                    image: null,
                    title: 'Novo local',
                    message: 'Encontramos novas pessoas ouvindo música perto de você',
                    time: '2h',
                    type: NotificationType.location,
                    userId: '4',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotification({
    required String? image,
    required String title,
    required String message,
    required String time,
    required NotificationType type,
    required String userId,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () => _notificationService.handleNotificationAction(context, type, userId),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              // Foto ou ícone
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: image == null ? AppColors.primary.withAlpha((0.1 * 255).round()) : null,
                  image: image != null
                      ? DecorationImage(
                          image: NetworkImage(image),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: image == null
                    ? Icon(
                        _getNotificationIcon(type),
                        color: AppColors.primary,
                        size: 24,
                      )
                    : null,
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
                        color: AppColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: const TextStyle(
                        color: AppColors.textLight,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // Tempo
              Text(
                time,
                style: const TextStyle(
                  color: AppColors.textLight,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.follow:
        return Icons.person_add_outlined;
      case NotificationType.like:
        return Icons.favorite_outline;
      case NotificationType.music:
        return Icons.music_note_outlined;
      case NotificationType.location:
        return Icons.location_on_outlined;
    }
  }
} 