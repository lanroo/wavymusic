import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:latlong2/latlong.dart';
import '../models/map_user.dart';
import '../theme/colors.dart';

class UserService {
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  // Usuário atual (mock)
  final MapUser currentUser = MapUser(
    id: 'current_user',
    name: 'Você',
    username: '@you',
    profileImage: 'https://xsgames.co/randomusers/assets/avatars/female/5.jpg',
    location: const LatLng(-23.5505, -46.6333),
    stats: UserStats(
      followers: 234,
      following: 567,
      totalPlays: 12345,
      topGenres: ['Pop', 'R&B', 'Dance'],
      currentStreak: '14 days',
    ),
    currentTrack: CurrentTrack(
      title: 'Anti-Hero',
      artist: 'Taylor Swift',
      albumArt: 'https://i.scdn.co/image/ab67616d0000b273bb54dde68cd23e2a268ae0f5',
      streamingService: 'spotify',
      stats: TrackStats(
        listenerCount: 45600,
        likeCount: 2300,
        genres: ['Pop'],
        duration: const Duration(minutes: 3, seconds: 21),
        energy: 'high',
      ),
      startedPlaying: DateTime.now().subtract(const Duration(minutes: 1)),
    ),
    mood: 'Feeling good 🎵',
  );

  // Lista de IDs de usuários que o usuário atual segue
  final Set<String> _followedUsers = {
    '6', // Lucas Silva (usuário regular)
    '8', // Pedro Santos (usuário regular)
  };

  // Verifica se o usuário atual está seguindo um usuário específico
  bool isFollowing(String userId) => _followedUsers.contains(userId);

  // Alterna o estado de seguir/deixar de seguir
  void toggleFollow(String userId) {
    if (isFollowing(userId)) {
      _followedUsers.remove(userId);
    } else {
      _followedUsers.add(userId);
    }
  }

  // Retorna a lista de IDs dos usuários que o usuário atual segue
  Set<String> get followedUsers => Set.from(_followedUsers);

  // Playlists do usuário
  final Map<String, List<String>> _playlists = {
    'Favorites': [],
    'Chill Vibes': [],
    'Party Mix': [],
  };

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
                  final trackInfo = _getTrackInfo(user);
                  addToPlaylist(playlist, '${trackInfo['title']}-${trackInfo['artist']}');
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
                final trackInfo = _getTrackInfo(user);
                addToPlaylist(name, '${trackInfo['title']}-${trackInfo['artist']}');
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
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    try {
      await Future.delayed(const Duration(seconds: 1));
      final trackInfo = _getTrackInfo(user);
      final report = {
        'userId': user.id,
        'reason': reason,
        'timestamp': DateTime.now().toIso8601String(),
        'reportedContent': {
          'track': trackInfo['title'],
          'artist': trackInfo['artist'],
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
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    try {
      final trackInfo = _getTrackInfo(user);
      final message = '''
🎵 Check out what I'm listening to on Wavy!

${trackInfo['title']}
by ${trackInfo['artist']}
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

  Map<String, String> _getTrackInfo(MapUser user) {
    if (user.currentTrack != null) {
      return {
        'title': user.currentTrack!.title,
        'artist': user.currentTrack!.artist,
      };
    } else if (user.musicPost != null) {
      return {
        'title': user.musicPost!.title,
        'artist': user.musicPost!.artist,
      };
    }
    return {'title': '', 'artist': ''};
  }
} 