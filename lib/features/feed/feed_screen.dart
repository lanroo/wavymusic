import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../models/map_user.dart';
import '../../services/user_service.dart';
import '../../theme/colors.dart';
import '../../services/audio_service.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> with SingleTickerProviderStateMixin {
  final UserService _userService = UserService();
  String _currentFilter = 'Following';
  late final AnimationController _albumArtController;
  late final Animation<double> _albumArtAnimation;
  final LayerLink _filterButtonLayerLink = LayerLink();
  OverlayEntry? _filterOverlay;

  final List<FilterOption> _filterOptions = [
    FilterOption(
      id: 'Following',
      label: 'Following',
      icon: Icons.people_outline,
      description: 'People you follow',
    ),
    FilterOption(
      id: 'Verified',
      label: 'Verified',
      icon: Icons.verified_outlined,
      description: 'Verified artists and creators',
    ),
    FilterOption(
      id: 'Recent',
      label: 'Recent',
      icon: Icons.access_time,
      description: 'Latest updates',
    ),
    FilterOption(
      id: 'Popular',
      label: 'Popular',
      icon: Icons.trending_up,
      description: 'Most listened',
    ),
  ];

  final List<MapUser> _users = [
    MapUser(
      id: '1',
      name: 'Anitta',
      username: '@anitta',
      profileImage: 'https://i.scdn.co/image/ab6761610000e5eb3549204f8fbfad4336b8ea4a',
      location: const LatLng(-23.5505, -46.6333),
      stats: UserStats(
        followers: 64300000, // 64.3M
        following: 1234,
        totalPlays: 987654,
        topGenres: ['Pop', 'Funk', 'Latin'],
        currentStreak: '30 days',
      ),
      currentTrack: CurrentTrack(
        title: 'Cruel Summer',
        artist: 'Taylor Swift',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273e787cffec20aa2a396a61647',
        streamingService: 'spotify',
        stats: TrackStats(
          listenerCount: 25600,
          likeCount: 1200,
          genres: ['Pop'],
          duration: const Duration(minutes: 2, seconds: 58),
          energy: 'high',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 1)),
      ),
      mood: 'Feeling the pop vibes 💃',
    ),
    MapUser(
      id: '2',
      name: 'Taylor Swift',
      username: '@taylorswift',
      profileImage: 'https://i.scdn.co/image/ab6761610000e5eb6a224073987b930f99adc706',
      location: const LatLng(-23.5505, -46.6333),
      stats: UserStats(
        followers: 95700000, // 95.7M
        following: 789,
        totalPlays: 1234567,
        topGenres: ['Pop', 'Country', 'Alternative'],
        currentStreak: '15 days',
      ),
      currentTrack: CurrentTrack(
        title: 'Dance The Night',
        artist: 'Dua Lipa',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273e04be1c50299eefcadde5d89',
        streamingService: 'spotify',
        stats: TrackStats(
          listenerCount: 18900,
          likeCount: 890,
          genres: ['Pop', 'Dance'],
          duration: const Duration(minutes: 2, seconds: 57),
          energy: 'high',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 3)),
      ),
      mood: 'Ready to dance 💫',
    ),
    MapUser(
      id: '3',
      name: 'Beyoncé',
      username: '@beyonce',
      profileImage: 'https://i.scdn.co/image/ab6761610000e5eb6d9fd59d2c1cfa12e26e4f18',
      location: const LatLng(-23.5505, -46.6333),
      stats: UserStats(
        followers: 315000000, // 315M
        following: 456,
        totalPlays: 2345678,
        topGenres: ['R&B', 'Pop', 'Soul'],
        currentStreak: '45 days',
      ),
      currentTrack: CurrentTrack(
        title: 'Kill Bill',
        artist: 'SZA',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b2730c471c36970b9406233842a5',
        streamingService: 'tidal',
        stats: TrackStats(
          listenerCount: 32100,
          likeCount: 1500,
          genres: ['R&B', 'Pop'],
          duration: const Duration(minutes: 2, seconds: 33),
          energy: 'medium',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 4)),
      ),
      mood: 'Feeling the R&B 👑',
    ),
    MapUser(
      id: '4',
      name: 'Bruno Mars',
      username: '@brunomars',
      profileImage: 'https://i.scdn.co/image/ab6761610000e5eb4a0d43bd0af7fb0e44175bc6',
      location: const LatLng(-23.5505, -46.6333),
      stats: UserStats(
        followers: 43200000, // 43.2M
        following: 321,
        totalPlays: 3456789,
        topGenres: ['Pop', 'R&B', 'Funk'],
        currentStreak: '21 days',
      ),
      currentTrack: CurrentTrack(
        title: 'As It Was',
        artist: 'Harry Styles',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273b46f74097655d7f353caab14',
        streamingService: 'spotify',
        stats: TrackStats(
          listenerCount: 28900,
          likeCount: 1340,
          genres: ['Pop', 'Rock'],
          duration: const Duration(minutes: 2, seconds: 47),
          energy: 'high',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 2)),
      ),
      mood: 'Vibing to this one 🎸',
    ),
    MapUser(
      id: '5',
      name: 'Camila Cabello',
      username: '@camila_cabello',
      profileImage: 'https://i.scdn.co/image/ab6761610000e5ebf4a0158ec2c8cc0f203761da',
      location: const LatLng(-23.5505, -46.6333),
      stats: UserStats(
        followers: 65400000, // 65.4M
        following: 567,
        totalPlays: 4567890,
        topGenres: ['Pop', 'Latin', 'Dance'],
        currentStreak: '14 days',
      ),
      currentTrack: CurrentTrack(
        title: 'vampire',
        artist: 'Olivia Rodrigo',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273e85259a1cae29a8d91f2093d',
        streamingService: 'spotify',
        stats: TrackStats(
          listenerCount: 24700,
          likeCount: 1150,
          genres: ['Pop', 'Alternative'],
          duration: const Duration(minutes: 3, seconds: 39),
          energy: 'medium',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
      mood: 'This song! 🎵',
    ),
    MapUser(
      id: '6',
      name: 'Lucas Silva',
      username: '@lucasbeats',
      profileImage: 'https://xsgames.co/randomusers/assets/avatars/male/1.jpg',
      location: const LatLng(-23.5505, -46.6333),
      stats: UserStats(
        followers: 342,
        following: 289,
        totalPlays: 15678,
        topGenres: ['Pop', 'Indie', 'Alternative'],
        currentStreak: '7 days',
      ),
      currentTrack: CurrentTrack(
        title: 'Flowers',
        artist: 'Miley Cyrus',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273f429549123dbe8552764ba1d',
        streamingService: 'spotify',
        stats: TrackStats(
          listenerCount: 15600,
          likeCount: 890,
          genres: ['Pop'],
          duration: const Duration(minutes: 3, seconds: 20),
          energy: 'high',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 2)),
      ),
      mood: 'Friday mood 🎉',
    ),
    MapUser(
      id: '7',
      name: 'Sofia Garcia',
      username: '@sofiavibes',
      profileImage: 'https://xsgames.co/randomusers/assets/avatars/female/2.jpg',
      location: const LatLng(-23.5505, -46.6333),
      stats: UserStats(
        followers: 567,
        following: 432,
        totalPlays: 23456,
        topGenres: ['R&B', 'Soul', 'Jazz'],
        currentStreak: '12 days',
      ),
      currentTrack: CurrentTrack(
        title: 'Unholy',
        artist: 'Sam Smith, Kim Petras',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273a935e4689f15953311772cc4',
        streamingService: 'spotify',
        stats: TrackStats(
          listenerCount: 18900,
          likeCount: 945,
          genres: ['Pop', 'Dance'],
          duration: const Duration(minutes: 2, seconds: 36),
          energy: 'high',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 1)),
      ),
      mood: 'Late night vibes 🌙',
    ),
    MapUser(
      id: '8',
      name: 'Pedro Santos',
      username: '@pedromusic',
      profileImage: 'https://xsgames.co/randomusers/assets/avatars/male/3.jpg',
      location: const LatLng(-23.5505, -46.6333),
      stats: UserStats(
        followers: 234,
        following: 345,
        totalPlays: 12345,
        topGenres: ['Rock', 'Alternative', 'Indie'],
        currentStreak: '5 days',
      ),
      currentTrack: CurrentTrack(
        title: 'Anti-Hero',
        artist: 'Taylor Swift',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273bb54dde68cd23e2a268ae0f5',
        streamingService: 'spotify',
        stats: TrackStats(
          listenerCount: 21300,
          likeCount: 1100,
          genres: ['Pop'],
          duration: const Duration(minutes: 3, seconds: 21),
          energy: 'medium',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 3)),
      ),
      mood: 'It\'s a Taylor kind of day 🎸',
    ),
    MapUser(
      id: '9',
      name: 'Ana Costa',
      username: '@anacosta',
      profileImage: 'https://xsgames.co/randomusers/assets/avatars/female/4.jpg',
      location: const LatLng(-23.5505, -46.6333),
      stats: UserStats(
        followers: 789,
        following: 567,
        totalPlays: 34567,
        topGenres: ['Pop', 'Latin', 'Dance'],
        currentStreak: '15 days',
      ),
      currentTrack: CurrentTrack(
        title: 'Last Night',
        artist: 'Morgan Wallen',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273b5411b95b819a8c02f553897',
        streamingService: 'spotify',
        stats: TrackStats(
          listenerCount: 16700,
          likeCount: 780,
          genres: ['Country', 'Pop'],
          duration: const Duration(minutes: 2, seconds: 44),
          energy: 'medium',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 2)),
      ),
      mood: 'Country vibes today 🤠',
    ),
    MapUser(
      id: '10',
      name: 'Thiago Oliveira',
      username: '@thiago.wav',
      profileImage: 'https://xsgames.co/randomusers/assets/avatars/male/5.jpg',
      location: const LatLng(-23.5505, -46.6333),
      stats: UserStats(
        followers: 456,
        following: 678,
        totalPlays: 28901,
        topGenres: ['Electronic', 'Dance', 'House'],
        currentStreak: '9 days',
      ),
      currentTrack: CurrentTrack(
        title: 'Rush',
        artist: 'Troye Sivan',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273e85259a1cae29a8d91f2093d',
        streamingService: 'spotify',
        stats: TrackStats(
          listenerCount: 19800,
          likeCount: 920,
          genres: ['Pop', 'Dance'],
          duration: const Duration(minutes: 3, seconds: 15),
          energy: 'high',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 4)),
      ),
      mood: 'Dance mode ON 🕺',
    ),
    MapUser(
      id: '11',
      name: 'Julia Lima',
      username: '@julialima',
      profileImage: 'https://xsgames.co/randomusers/assets/avatars/female/6.jpg',
      location: const LatLng(-23.5505, -46.6333),
      stats: UserStats(
        followers: 678,
        following: 543,
        totalPlays: 45678,
        topGenres: ['Pop', 'R&B', 'Soul'],
        currentStreak: '20 days',
      ),
      currentTrack: CurrentTrack(
        title: 'Paint The Town Red',
        artist: 'Doja Cat',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273c6f1837c41856c7e32c07ff2',
        streamingService: 'spotify',
        stats: TrackStats(
          listenerCount: 22400,
          likeCount: 1150,
          genres: ['Pop', 'Hip Hop'],
          duration: const Duration(minutes: 3, seconds: 50),
          energy: 'high',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 3)),
      ),
      mood: 'Feeling this beat 💃',
    ),
    MapUser(
      id: '12',
      name: 'Rafael Santos',
      username: '@rafabeats',
      profileImage: 'https://xsgames.co/randomusers/assets/avatars/male/7.jpg',
      location: const LatLng(-23.5505, -46.6333),
      stats: UserStats(
        followers: 345,
        following: 432,
        totalPlays: 19876,
        topGenres: ['Hip Hop', 'Rap', 'Trap'],
        currentStreak: '8 days',
      ),
      currentTrack: CurrentTrack(
        title: 'Karma',
        artist: 'Taylor Swift',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273bb54dde68cd23e2a268ae0f5',
        streamingService: 'spotify',
        stats: TrackStats(
          listenerCount: 17800,
          likeCount: 890,
          genres: ['Pop'],
          duration: const Duration(minutes: 3, seconds: 24),
          energy: 'high',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 1)),
      ),
      mood: 'Karma is my boyfriend 😎',
    ),
    MapUser(
      id: '13',
      name: 'Marina Costa',
      username: '@marinacosta',
      profileImage: 'https://xsgames.co/randomusers/assets/avatars/female/8.jpg',
      location: const LatLng(-23.5505, -46.6333),
      stats: UserStats(
        followers: 567,
        following: 678,
        totalPlays: 23456,
        topGenres: ['Alternative', 'Indie', 'Rock'],
        currentStreak: '11 days',
      ),
      currentTrack: CurrentTrack(
        title: 'Vampire',
        artist: 'Olivia Rodrigo',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273e85259a1cae29a8d91f2093d',
        streamingService: 'spotify',
        stats: TrackStats(
          listenerCount: 20100,
          likeCount: 980,
          genres: ['Pop', 'Alternative'],
          duration: const Duration(minutes: 3, seconds: 39),
          energy: 'medium',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 2)),
      ),
      mood: 'Feeling dramatic 🖤',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _albumArtController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    );

    _albumArtAnimation = Tween<double>(
      begin: 0,
      end: 2 * 3.14159, // 360 graus em radianos
    ).animate(_albumArtController);

    _albumArtController.repeat();
  }

  @override
  void dispose() {
    _filterOverlay?.remove();
    _albumArtController.dispose();
    super.dispose();
  }

  List<MapUser> get _filteredUsers {
    switch (_currentFilter) {
      case 'Following':
        return _users.where((user) => _userService.isFollowing(user.id)).toList();
      case 'Verified':
        return _users.where((user) => 
          user.stats.followers > 500000 || // Mais de 500K seguidores
          ['Camila Cabello', 'Bruno Mars', 'Anitta', 'Beyoncé', 'Taylor Swift'] // Artistas verificados
              .contains(user.name)
        ).toList();
      case 'Recent':
        return List.from(_users)
          ..sort((a, b) => b.currentTrack.startedPlaying.compareTo(a.currentTrack.startedPlaying));
      case 'Popular':
        return List.from(_users)
          ..sort((a, b) => b.currentTrack.stats.listenerCount.compareTo(a.currentTrack.stats.listenerCount));
      default:
        return _users;
    }
  }

  void _toggleFilterMenu() {
    if (_filterOverlay == null) {
      _showFilterMenu();
    } else {
      _hideFilterMenu();
    }
  }

  void _hideFilterMenu() {
    _filterOverlay?.remove();
    _filterOverlay = null;
  }

  void _showFilterMenu() {
    final overlay = Overlay.of(context);
    final renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _filterOverlay = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _hideFilterMenu,
              behavior: HitTestBehavior.opaque,
              child: Container(color: Colors.transparent),
            ),
          ),
          Positioned(
            width: 200,
            child: CompositedTransformFollower(
              link: _filterButtonLayerLink,
              offset: const Offset(0, 40),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primary.withAlpha((0.1 * 255).round()),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: _filterOptions.map((option) => InkWell(
                      onTap: () {
                        setState(() => _currentFilter = option.id);
                        _hideFilterMenu();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: _currentFilter == option.id
                              ? AppColors.primary.withAlpha((0.1 * 255).round())
                              : null,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              option.icon,
                              size: 18,
                              color: _currentFilter == option.id
                                  ? AppColors.primary
                                  : AppColors.text,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                option.label,
                                style: TextStyle(
                                  color: _currentFilter == option.id
                                      ? AppColors.primary
                                      : AppColors.text,
                                  fontSize: 14,
                                  fontWeight: _currentFilter == option.id
                                      ? FontWeight.w500
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                            if (_currentFilter == option.id)
                              const Icon(
                                Icons.check,
                                size: 16,
                                color: AppColors.primary,
                              ),
                          ],
                        ),
                      ),
                    )).toList(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    overlay.insert(_filterOverlay!);
  }

  bool _isVerified(MapUser user) {
    return user.stats.followers > 500000 || // Mais de 500K seguidores
        ['Camila Cabello', 'Bruno Mars', 'Anitta', 'Beyoncé', 'Taylor Swift'] // Artistas verificados
            .contains(user.name);
  }

  Widget _buildMusicCard(MapUser user) {
    final isVerified = _isVerified(user);
    
    return Card(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: AppColors.primary.withAlpha((0.1 * 255).round()),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User info
            Row(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundImage: NetworkImage(user.profileImage!),
                    ),
                    if (isVerified)
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.verified,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(
                              color: AppColors.text,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (isVerified) ...[
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.verified,
                              size: 16,
                              color: AppColors.primary,
                            ),
                          ],
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            user.username,
                            style: const TextStyle(
                              color: AppColors.textLight,
                              fontSize: 14,
                            ),
                          ),
                          if (isVerified) ...[
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withAlpha((0.1 * 255).round()),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.people_outline,
                                    size: 12,
                                    color: AppColors.primary.withAlpha((0.8 * 255).round()),
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    _formatNumber(user.stats.followers),
                                    style: TextStyle(
                                      color: AppColors.primary.withAlpha((0.8 * 255).round()),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _userService.isFollowing(user.id)
                        ? Icons.person_remove_outlined
                        : Icons.person_add_outlined,
                    color: _userService.isFollowing(user.id)
                        ? AppColors.primary
                        : AppColors.text,
                  ),
                  onPressed: () {
                    setState(() {
                      _userService.toggleFollow(user.id);
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Album art and track info
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Album art with rotation animation
                AnimatedBuilder(
                  animation: _albumArtAnimation,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: _albumArtAnimation.value,
                      child: Container(
                        width: 80,
                        height: 80,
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
                const SizedBox(width: 16),
                // Track info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.currentTrack.title,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.currentTrack.artist,
                        style: const TextStyle(
                          color: AppColors.textLight,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Stats row
                      Row(
                        children: [
                          Icon(
                            Icons.headphones,
                            size: 16,
                            color: AppColors.primary.withAlpha((0.8 * 255).round()),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${user.currentTrack.stats.listenerCount}',
                            style: TextStyle(
                              color: AppColors.primary.withAlpha((0.8 * 255).round()),
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Icon(
                            Icons.favorite,
                            size: 16,
                            color: AppColors.primary.withAlpha((0.8 * 255).round()),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${user.currentTrack.stats.likeCount}',
                            style: TextStyle(
                              color: AppColors.primary.withAlpha((0.8 * 255).round()),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(
                  icon: Icons.playlist_add,
                  label: 'Add',
                  onTap: () => _userService.showPlaylistSelector(context, user),
                ),
                _buildActionButton(
                  icon: Icons.share_outlined,
                  label: 'Share',
                  onTap: () => _userService.shareTrack(context, user),
                ),
                _buildActionButton(
                  icon: Icons.more_horiz,
                  label: 'More',
                  onTap: () => _showOptionsMenu(context, user),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            Icon(icon, color: AppColors.text),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textLight,
                fontSize: 12,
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
                _userService.isFollowing(user.id) ? 'Unfollow' : 'Follow',
                style: const TextStyle(color: AppColors.text),
              ),
              onTap: () {
                setState(() {
                  _userService.toggleFollow(user.id);
                });
                Navigator.pop(context);
              },
            ),
            const ListTile(
              leading: Icon(Icons.block, color: AppColors.error),
              title: Text(
                'Report',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredUsers = _filteredUsers;
    final currentOption = _filterOptions.firstWhere((o) => o.id == _currentFilter);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/profile'),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundImage: NetworkImage(_userService.currentUser.profileImage!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Filtro atual
                  CompositedTransformTarget(
                    link: _filterButtonLayerLink,
                    child: InkWell(
                      onTap: _toggleFilterMenu,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.primary.withAlpha((0.2 * 255).round()),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              currentOption.icon,
                              size: 16,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              currentOption.label,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 2),
                            const Icon(
                              Icons.arrow_drop_down,
                              color: AppColors.primary,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () => Navigator.pushNamed(context, '/notifications'),
                    color: AppColors.text,
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => Navigator.pushNamed(context, '/settings'),
                    color: AppColors.text,
                  ),
                ],
              ),
            ),

            // Feed
            Expanded(
              child: filteredUsers.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          currentOption.icon,
                          size: 48,
                          color: AppColors.textLight,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Nothing here yet',
                          style: TextStyle(
                            color: AppColors.text,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getEmptyStateMessage(_currentFilter),
                          style: const TextStyle(
                            color: AppColors.textLight,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filteredUsers.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final user = filteredUsers[index];
                      return TrackVisibilityDetector(
                        trackId: user.id,
                        audioUrl: 'https://example.com/audio/${user.currentTrack.title}.mp3',
                        child: _buildMusicCard(user),
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }

  String _getEmptyStateMessage(String filter) {
    switch (filter) {
      case 'Following':
        return 'Start following people to see their music here!\nExplore other filters to find new people.';
      case 'Verified':
        return 'No verified artists are sharing music right now.\nCheck back later!';
      case 'Recent':
        return 'No recent activity to show.\nTry a different filter!';
      case 'Popular':
        return 'No trending tracks at the moment.\nBe the first to share something!';
      default:
        return 'Try a different filter to find more people';
    }
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}

class FilterOption {
  final String id;
  final String label;
  final IconData icon;
  final String description;

  const FilterOption({
    required this.id,
    required this.label,
    required this.icon,
    required this.description,
  });
} 