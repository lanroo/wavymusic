import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../models/map_user.dart';
import '../theme/colors.dart';

class UserService {
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  // Simula um banco de dados local
  final Map<String, bool> _followedUsers = {};
  final Map<String, List<String>> _playlists = {
    'Favorites': [],
    'Chill Vibes': [],
    'Party Mix': [],
  };

  bool isFollowing(String userId) => _followedUsers[userId] ?? false;

  void toggleFollow(String userId) {
    _followedUsers[userId] = !isFollowing(userId);
  }

  void addToPlaylist(String playlistName, String trackId) {
    if (_playlists.containsKey(playlistName)) {
      _playlists[playlistName]!.add(trackId);
    }
  }

  List<String> get playlists => _playlists.keys.toList();

  void showPlaylistSelector(BuildContext context, MapUser user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add to Playlist',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ...playlists.map(
              (playlist) => ListTile(
                leading: const Icon(Icons.playlist_play, color: AppColors.text),
                title: Text(
                  playlist,
                  style: const TextStyle(color: AppColors.text),
                ),
                onTap: () {
                  addToPlaylist(playlist, '${user.currentTrack.title}-${user.currentTrack.artist}');
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Added to $playlist'),
                      backgroundColor: AppColors.surface,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add, color: AppColors.primary),
              title: const Text(
                'Create New Playlist',
                style: TextStyle(color: AppColors.primary),
              ),
              onTap: () {
                Navigator.pop(context);
                _showCreatePlaylistDialog(context, user);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCreatePlaylistDialog(BuildContext context, MapUser user) {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Create Playlist',
          style: TextStyle(color: AppColors.text),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: textController,
              style: const TextStyle(color: AppColors.text),
              decoration: const InputDecoration(
                hintText: 'Playlist name',
                hintStyle: TextStyle(color: AppColors.textLight),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.textLight),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: AppColors.primary),
                ),
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textLight),
            ),
          ),
          TextButton(
            onPressed: () {
              final name = textController.text.trim();
              if (name.isNotEmpty) {
                _playlists[name] = [];
                addToPlaylist(name, '${user.currentTrack.title}-${user.currentTrack.artist}');
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Created playlist "$name" and added track'),
                    backgroundColor: AppColors.surface,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text(
              'Create',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  void showReportDialog(BuildContext context, MapUser user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Report User',
          style: TextStyle(color: AppColors.text),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.block, color: AppColors.error),
              title: const Text(
                'Inappropriate Content',
                style: TextStyle(color: AppColors.text),
              ),
              onTap: () => _submitReport(context, user, 'inappropriate'),
            ),
            ListTile(
              leading: const Icon(Icons.copyright, color: AppColors.error),
              title: const Text(
                'Copyright Violation',
                style: TextStyle(color: AppColors.text),
              ),
              onTap: () => _submitReport(context, user, 'copyright'),
            ),
            ListTile(
              leading: const Icon(Icons.person_off, color: AppColors.error),
              title: const Text(
                'Fake Profile',
                style: TextStyle(color: AppColors.text),
              ),
              onTap: () => _submitReport(context, user, 'fake'),
            ),
            ListTile(
              leading: const Icon(Icons.warning, color: AppColors.error),
              title: const Text(
                'Other',
                style: TextStyle(color: AppColors.text),
              ),
              onTap: () => _submitReport(context, user, 'other'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitReport(BuildContext context, MapUser user, String reason) async {
    // Guarda o contexto antes da operação assíncrona
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      // Simula uma chamada de API
      await Future.delayed(const Duration(seconds: 1));
      
      // Em produção, aqui faria uma chamada para o backend
      final report = {
        'userId': user.id,
        'reason': reason,
        'timestamp': DateTime.now().toIso8601String(),
        'reportedContent': {
          'track': user.currentTrack.title,
          'artist': user.currentTrack.artist,
        },
      };
      debugPrint('Report enviado: $report');

      navigator.pop();
      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Text('Report submitted. Thank you for helping keep Wavy safe.'),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Text('Failed to submit report. Please try again.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> shareTrack(BuildContext context, MapUser user) async {
    // Guarda o contexto antes da operação assíncrona
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    try {
      final track = user.currentTrack;
      final message = '''
🎵 Check out what I'm listening to on Wavy!

${track.title}
by ${track.artist}
''';

      await Share.share(
        message,
        subject: 'Check out this song on Wavy!',
      );
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Text('Failed to share track. Please try again.'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
} 