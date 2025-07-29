import 'package:flutter/material.dart';
import '../../theme/colors.dart';
import '../../components/app_bar/wavy_app_bar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: WavyAppBar(
        title: 'Configurações',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              'Conta',
              [
                _buildOption(
                  icon: Icons.person_outline,
                  title: 'Informações da Conta',
                  onTap: () {},
                ),
                _buildOption(
                  icon: Icons.security,
                  title: 'Segurança',
                  onTap: () {},
                ),
                _buildOption(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacidade',
                  onTap: () {},
                ),
              ],
            ),
            _buildSection(
              'Preferências',
              [
                _buildOption(
                  icon: Icons.notifications_outlined,
                  title: 'Notificações',
                  onTap: () {},
                ),
                _buildOption(
                  icon: Icons.music_note_outlined,
                  title: 'Streaming',
                  subtitle: 'Spotify',
                  onTap: () {},
                ),
                _buildOption(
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
                _buildOption(
                  icon: Icons.help_outline,
                  title: 'Central de Ajuda',
                  onTap: () {},
                ),
                _buildOption(
                  icon: Icons.info_outline,
                  title: 'Sobre',
                  onTap: () {},
                ),
                _buildOption(
                  icon: Icons.description_outlined,
                  title: 'Termos de Uso',
                  onTap: () {},
                ),
              ],
            ),
            _buildSection(
              'Dados',
              [
                _buildOption(
                  icon: Icons.download_outlined,
                  title: 'Baixar Meus Dados',
                  onTap: () {},
                ),
                _buildOption(
                  icon: Icons.delete_outline,
                  title: 'Excluir Conta',
                  onTap: () {},
                  isDestructive: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textLight,
            ),
          ),
        ),
        ...children,
        const Divider(height: 1),
      ],
    );
  }

  Widget _buildOption({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                      fontSize: 16,
                      color: isDestructive ? AppColors.error : AppColors.text,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textLight,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (!isDestructive)
              const Icon(
                Icons.chevron_right,
                color: AppColors.textLight,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
} 