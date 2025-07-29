import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../theme/colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header com botão de voltar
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
                      'Configurações',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40), // Para manter o título centralizado
                ],
              ),
            ),
            // Lista de configurações
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildSection(
                    'Conta',
                    [
                      _buildSettingItem(
                        icon: Icons.person_outline,
                        title: 'Informações da Conta',
                        onTap: () {},
                      ),
                      _buildSettingItem(
                        icon: Icons.shield_outlined,
                        title: 'Segurança',
                        onTap: () {},
                      ),
                      _buildSettingItem(
                        icon: Icons.lock_outline,
                        title: 'Privacidade',
                        onTap: () {},
                      ),
                    ],
                  ),
                  _buildSection(
                    'Preferências',
                    [
                      _buildSettingItem(
                        icon: Icons.notifications_outlined,
                        title: 'Notificações',
                        onTap: () {},
                      ),
                      _buildSettingItem(
                        icon: Icons.music_note_outlined,
                        title: 'Streaming',
                        subtitle: 'Spotify',
                        onTap: () {},
                      ),
                      _buildSettingItem(
                        icon: Icons.language,
                        title: 'Idioma',
                        subtitle: 'Português',
                        onTap: () {},
                      ),
                    ],
                  ),
                  _buildSection(
                    'Ajuda',
                    [
                      _buildSettingItem(
                        icon: Icons.help_outline,
                        title: 'Central de Ajuda',
                        onTap: () {},
                      ),
                      _buildSettingItem(
                        icon: Icons.info_outline,
                        title: 'Sobre',
                        onTap: () {},
                      ),
                      _buildSettingItem(
                        icon: Icons.description_outlined,
                        title: 'Termos de Uso',
                        onTap: () {},
                      ),
                    ],
                  ),
                  _buildSection(
                    'Dados',
                    [
                      _buildSettingItem(
                        icon: Icons.download_outlined,
                        title: 'Baixar Meus Dados',
                        onTap: () {},
                      ),
                      _buildSettingItem(
                        icon: Icons.delete_outline,
                        title: 'Excluir Conta',
                        isDestructive: true,
                        onTap: () {
                          _showDeleteAccountDialog(context);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(
            title,
            style: TextStyle(
              color: AppColors.textLight,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: items,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppColors.primary.withAlpha((0.1 * 255).round()),
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isDestructive ? AppColors.error : AppColors.text,
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isDestructive ? AppColors.error : AppColors.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AppColors.textLight,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isDestructive ? AppColors.error : AppColors.textLight,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Excluir Conta',
          style: TextStyle(
            color: AppColors.text,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: const Text(
          'Tem certeza que deseja excluir sua conta? Esta ação não pode ser desfeita.',
          style: TextStyle(
            color: AppColors.textLight,
            fontSize: 16,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Cancelar',
              style: TextStyle(
                color: AppColors.textLight,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              final navigator = Navigator.of(dialogContext);
              final mainNavigator = Navigator.of(context);
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              navigator.pop(); // Fecha o dialog de confirmação

              // Mostra loading
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (loadingContext) => Center(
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
                          'Excluindo conta...',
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
                final authService = AuthService();
                await authService.init();
                if (context.mounted) {
                  await authService.deleteAccount(mainNavigator);
                }
              } catch (e) {
                if (context.mounted) {
                  mainNavigator.pop(); // Fecha o loading
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(
                      content: Text('Erro ao excluir conta. Tente novamente.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text(
              'Excluir',
              style: TextStyle(
                color: AppColors.error,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
} 