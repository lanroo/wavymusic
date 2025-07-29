import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../components/app_bar/wavy_app_bar_button.dart';
import '../../components/music_visualizer.dart';
import '../../models/map_user.dart';
import '../../services/audio_service.dart';
import '../../services/user_service.dart';
import '../../theme/colors.dart';
import '../notifications/notifications_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> with SingleTickerProviderStateMixin {
  final _userService = UserService();
  String _selectedGenre = 'Pop';
  String _selectedFilter = 'Recent';
  final List<String> _filters = ['Recent', 'Popular', 'Following'];
  late final AnimationController _albumArtController;
  late final Animation<double> _albumArtAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }

  void _setupAnimations() {
    _albumArtController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );

    _albumArtAnimation = Tween<double>(
      begin: 0,
      end: 2 * 3.14159, // 360 graus em radianos
    ).animate(_albumArtController);

    _albumArtController.repeat();
  }

  @override
  void dispose() {
    _albumArtController.dispose();
    super.dispose();
  }

  final List<MapUser> _users = [
    MapUser(
      id: '1',
      name: 'Sofia Garcia',
      username: '@sofiabeats',
      profileImage: 'https://randomuser.me/api/portraits/women/1.jpg',
      location: LatLng(-23.5505, -46.6333),
      currentTrack: CurrentTrack(
        title: 'Midnight Rain',
        artist: 'Taylor Swift',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273bb54dde68cd23e2a268ae0f5',
        streamingService: 'Spotify',
        stats: TrackStats(
          listenerCount: 1243,
          likeCount: 856,
          genres: ['Pop', 'Indie Pop'],
          duration: const Duration(minutes: 3, seconds: 42),
          energy: 'Chill',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 2)),
      ),
      mood: 'Relaxed',
      stats: UserStats(
        followers: 1234,
        following: 891,
        totalPlays: 15678,
        topGenres: ['Pop', 'Indie', 'Alternative'],
        currentStreak: '5 days',
      ),
    ),
    MapUser(
      id: '2',
      name: 'Lucas Silva',
      username: '@lucasbeats',
      profileImage: 'https://randomuser.me/api/portraits/men/2.jpg',
      location: LatLng(-23.5505, -46.6333),
      currentTrack: CurrentTrack(
        title: 'Blinding Lights',
        artist: 'The Weeknd',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273a1fc74fa078f94ae28ac29ad',
        streamingService: 'Apple Music',
        stats: TrackStats(
          listenerCount: 2567,
          likeCount: 1432,
          genres: ['Pop', 'Synth-pop'],
          duration: const Duration(minutes: 3, seconds: 20),
          energy: 'High',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 1)),
      ),
      mood: 'Energetic',
      stats: UserStats(
        followers: 2345,
        following: 1123,
        totalPlays: 23456,
        topGenres: ['Pop', 'R&B', 'Electronic'],
        currentStreak: '12 days',
      ),
    ),
  ];

  List<MapUser> get _filteredUsers {
    return _users.where((user) {
      // Filtrar por gênero
      if (_selectedGenre != 'All') {
        final hasGenre = user.currentTrack.stats.genres.contains(_selectedGenre) ||
            user.stats.topGenres.contains(_selectedGenre);
        if (!hasGenre) return false;
      }

      return true;
    }).toList()
      ..sort((a, b) {
      
        switch (_selectedFilter) {
          case 'Popular':
            return b.currentTrack.stats.listenerCount
                .compareTo(a.currentTrack.stats.listenerCount);
          case 'Following':
            return b.stats.followers.compareTo(a.stats.followers);
          case 'Recent':
          default:
            return b.currentTrack.startedPlaying
                .compareTo(a.currentTrack.startedPlaying);
        }
      });
  }

  void _showFilterSheet() {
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
              'Sort By',
              style: TextStyle(
                color: AppColors.text,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ...List.generate(
              _filters.length,
              (index) => ListTile(
                title: Text(
                  _filters[index],
                  style: TextStyle(
                    color: _selectedFilter == _filters[index]
                        ? AppColors.primary
                        : AppColors.text,
                    fontWeight: _selectedFilter == _filters[index]
                        ? FontWeight.w600
                        : FontWeight.w400,
                  ),
                ),
                leading: Icon(
                  _getFilterIcon(_filters[index]),
                  color: _selectedFilter == _filters[index]
                      ? AppColors.primary
                      : AppColors.textLight,
                ),
                trailing: _selectedFilter == _filters[index]
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  setState(() {
                    _selectedFilter = _filters[index];
                  });
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOptionsMenu(BuildContext context, MapUser user) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                _userService.isFollowing(user.id)
                    ? Icons.person_remove_outlined
                    : Icons.person_add_outlined,
                color: AppColors.text,
              ),
              title: Text(
                _userService.isFollowing(user.id) ? 'Unfollow User' : 'Follow User',
                style: const TextStyle(color: AppColors.text),
              ),
              onTap: () {
                _userService.toggleFollow(user.id);
                Navigator.pop(context);
                setState(() {}); // Atualiza a UI
              },
            ),
            ListTile(
              leading: const Icon(Icons.playlist_add, color: AppColors.text),
              title: const Text(
                'Add to Playlist',
                style: TextStyle(color: AppColors.text),
              ),
              onTap: () {
                Navigator.pop(context);
                _userService.showPlaylistSelector(context, user);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined, color: AppColors.text),
              title: const Text(
                'Share',
                style: TextStyle(color: AppColors.text),
              ),
              onTap: () {
                Navigator.pop(context);
                _userService.shareTrack(context, user);
              },
            ),
            ListTile(
              leading: const Icon(Icons.flag_outlined, color: AppColors.error),
              title: const Text(
                'Report',
                style: TextStyle(color: AppColors.error),
              ),
              onTap: () {
                Navigator.pop(context);
                _userService.showReportDialog(context, user);
              },
            ),
          ],
        ),
      ),
    );
  }

  IconData _getFilterIcon(String filter) {
    switch (filter) {
      case 'Recent':
        return Icons.access_time;
      case 'Popular':
        return Icons.trending_up;
      case 'Following':
        return Icons.people_outline;
      default:
        return Icons.sort;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredUsers = _filteredUsers;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  // Profile button
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const ProfileScreen()),
                      );
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary.withAlpha((0.2 * 255).round()),
                          width: 2,
                        ),
                        image: const DecorationImage(
                          image: NetworkImage('https://randomuser.me/api/portraits/men/1.jpg'),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Title and subtitle
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Feed',
                          style: TextStyle(
                            color: AppColors.text,
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          'São Paulo, SP',
                          style: TextStyle(
                            color: AppColors.textLight,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Action buttons
                  Row(
                    children: [
                      WavyAppBarButton(
                        icon: Icons.notifications_outlined,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const NotificationsScreen()),
                          );
                        },
                        showBadge: true,
                      ),
                      const SizedBox(width: 8),
                      WavyAppBarButton(
                        icon: Icons.sort,
                        onTap: _showFilterSheet,
                      ),
                      const SizedBox(width: 8),
                      WavyAppBarButton(
                        icon: Icons.settings_outlined,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const SettingsScreen()),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Genre filters
            Container(
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.background,
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.primary.withAlpha((0.05 * 255).round()),
                    width: 1,
                  ),
                ),
              ),
              child: _buildTrendingGenres(),
            ),
            // Posts list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: filteredUsers.length,
                itemBuilder: (context, index) {
                  final user = filteredUsers[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildMusicPost(context, user),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendingGenres() {
    final genres = ['All', 'Pop', 'Hip Hop', 'Rock', 'Electronic', 'R&B', 'Latin'];
    
    return Container(
      height: 40,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: genres.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedGenre == genres[index];
          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(
                genres[index],
                style: TextStyle(
                  color: isSelected ? AppColors.text : AppColors.textLight,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
              selected: isSelected,
              selectedColor: AppColors.primary.withAlpha((0.2 * 255).round()),
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected 
                    ? AppColors.primary.withAlpha((0.5 * 255).round())
                    : AppColors.surface,
                  width: 1,
                ),
              ),
              onSelected: (bool selected) {
                setState(() {
                  _selectedGenre = selected ? genres[index] : 'All';
                });
              },
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMusicPost(BuildContext context, MapUser user) {
    return TrackVisibilityDetector(
      trackId: '${user.id}-${user.currentTrack.title}',
      audioUrl: 'https://example.com/preview/${user.currentTrack.title}.mp3', // URL de preview da música
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabeçalho do post
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: user.profileImage != null
                        ? NetworkImage(user.profileImage!)
                        : null,
                    child: user.profileImage == null
                        ? const Icon(Icons.person_outline)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            color: AppColors.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          user.username,
                          style: const TextStyle(
                            color: AppColors.textLight,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_horiz, color: AppColors.textLight),
                    onPressed: () => _showOptionsMenu(context, user),
                  ),
                ],
              ),
            ),
            // Capa do álbum com animação
            if (user.currentTrack.albumArt != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AnimatedBuilder(
                    animation: _albumArtAnimation,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _albumArtAnimation.value,
                        child: Container(
                          width: 250,
                          height: 250,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            image: DecorationImage(
                              image: NetworkImage(user.currentTrack.albumArt!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            // Informações da música
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getStreamingColor(user.currentTrack.streamingService)
                              .withAlpha((0.1 * 255).round()),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          user.currentTrack.streamingService,
                          style: TextStyle(
                            color: _getStreamingColor(user.currentTrack.streamingService),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            MusicVisualizer(
                              energy: user.currentTrack.stats.energy,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              user.currentTrack.stats.energy,
                              style: const TextStyle(
                                color: AppColors.text,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.currentTrack.title,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    user.currentTrack.artist,
                    style: const TextStyle(
                      color: AppColors.textLight,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Barra de progresso
                  Stack(
                    children: [
                      Container(
                        width: double.infinity,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: 0.7, // Simulando progresso
                        child: Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Duração
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _formatDuration(Duration(minutes: 2, seconds: 30)), // Simulando tempo atual
                        style: const TextStyle(
                          color: AppColors.textLight,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        _formatDuration(user.currentTrack.stats.duration),
                        style: const TextStyle(
                          color: AppColors.textLight,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildStatButton(
                        Icons.favorite_border,
                        user.currentTrack.stats.likeCount.toString(),
                      ),
                      const SizedBox(width: 24),
                      _buildStatButton(
                        Icons.headphones,
                        user.currentTrack.stats.listenerCount.toString(),
                      ),
                      const SizedBox(width: 24),
                      _buildStatButton(
                        Icons.share,
                        'Share',
                      ),
                      const Spacer(),
                      Text(
                        _getTimeAgo(user.currentTrack.startedPlaying),
                        style: const TextStyle(
                          color: AppColors.textLight,
                          fontSize: 12,
                        ),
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

  Widget _buildStatButton(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textLight, size: 20),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textLight,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Color _getStreamingColor(String service) {
    switch (service.toLowerCase()) {
      case 'spotify':
        return AppColors.spotify;
      case 'apple music':
        return AppColors.appleMusic;
      case 'youtube':
        return AppColors.youtube;
      default:
        return AppColors.primary;
    }
  }

  String _getTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
} 