import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/theme_service.dart';
import '../../theme/colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ThemeService _themeService = ThemeService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        Icons.arrow_back,
                        color: Theme.of(context).iconTheme.color,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Configurações',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge?.color,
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
                    'Aparência',
                    [
                      _buildSettingItem(
                        icon: _themeService.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                        title: 'Tema',
                        subtitle: _themeService.currentThemeName,
                        onTap: () => _showThemeDialog(),
                      ),
                    ],
                  ),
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
              color: Theme.of(context).brightness == Brightness.dark 
                  ? AppColors.textLight 
                  : AppColors.lightTextLight,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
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
              color: isDestructive ? AppColors.error : Theme.of(context).iconTheme.color,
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
                      color: isDestructive ? AppColors.error : Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark 
                            ? AppColors.textLight 
                            : AppColors.lightTextLight,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: isDestructive ? AppColors.error : (Theme.of(context).brightness == Brightness.dark 
                  ? AppColors.textLight 
                  : AppColors.lightTextLight),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: Text(
          'Selecionar Tema',
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildThemeOption(
              title: 'Claro',
              icon: Icons.light_mode,
              isSelected: _themeService.isLightMode,
              onTap: () async {
                final navigator = Navigator.of(context);
                await _themeService.setThemeMode(ThemeMode.light);
                if (mounted) {
                  setState(() {});
                  navigator.pop();
                }
              },
            ),
            _buildThemeOption(
              title: 'Escuro',
              icon: Icons.dark_mode,
              isSelected: _themeService.isDarkMode,
              onTap: () async {
                final navigator = Navigator.of(context);
                await _themeService.setThemeMode(ThemeMode.dark);
                if (mounted) {
                  setState(() {});
                  navigator.pop();
                }
              },
            ),
            _buildThemeOption(
              title: 'Sistema',
              icon: Icons.settings_suggest,
              isSelected: _themeService.isSystemMode,
              onTap: () async {
                final navigator = Navigator.of(context);
                await _themeService.setThemeMode(ThemeMode.system);
                if (mounted) {
                  setState(() {});
                  navigator.pop();
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : Theme.of(context).iconTheme.color,
              size: 24,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected ? AppColors.primary : Theme.of(context).textTheme.bodyLarge?.color,
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check,
                color: AppColors.primary,
                size: 20,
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
        backgroundColor: Theme.of(context).cardColor,
        title: Text(
          'Excluir Conta',
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Tem certeza que deseja excluir sua conta? Esta ação não pode ser desfeita.',
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark 
                ? AppColors.textLight 
                : AppColors.lightTextLight,
            fontSize: 16,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancelar',
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark 
                    ? AppColors.textLight 
                    : AppColors.lightTextLight,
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
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Excluindo conta...',
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyLarge?.color,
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