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

class _FeedScreenState extends State<FeedScreen> with TickerProviderStateMixin {
  final UserService _userService = UserService();
  String _currentFilter = 'Following';
  late final AnimationController _albumArtController;
  late final Animation<double> _albumArtAnimation;
  final LayerLink _filterButtonLayerLink = LayerLink();
  OverlayEntry? _filterOverlay;
  late final TabController _tabController;

  final List<FilterOption> _filterOptions = [
    FilterOption(
      id: 'Following',
      label: 'Following',
      icon: Icons.people_outline,
      description: 'People you follow',
    ),
    FilterOption(
      id: 'Popular',
      label: 'Popular',
      icon: Icons.trending_up,
      description: 'Most listened',
    ),
  ];

  final List<MapUser> _users = [
    // Artistas verificados com posts musicais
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
      musicPost: MusicPost(
        title: 'Envolver',
        artist: 'Anitta',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273e23c2b02e1e0c3b9d2c3a5a6',
        streamingService: 'spotify',
        stats: TrackStats(
          listenerCount: 125000,
          likeCount: 8500,
          genres: ['Pop', 'Funk'],
          duration: const Duration(minutes: 3, seconds: 15),
          energy: 'high',
        ),
        postedAt: DateTime.now().subtract(const Duration(minutes: 30)),
        postType: 'new_release',
        message: 'Minha nova música acabou de sair! Espero que vocês amem tanto quanto eu amo! 💃🎵',
      ),
      mood: 'Excited about my new release! 🚀',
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
      musicPost: MusicPost(
        title: 'Crazy In Love',
        artist: 'Beyoncé',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b2736d9f0ec2c2b4e4b7d2c5a8a9',
        streamingService: 'tidal',
        stats: TrackStats(
          listenerCount: 89000,
          likeCount: 12000,
          genres: ['R&B', 'Pop'],
          duration: const Duration(minutes: 3, seconds: 56),
          energy: 'high',
        ),
        postedAt: DateTime.now().subtract(const Duration(hours: 2)),
        postType: 'throwback',
        message: 'Throwback to this classic! Still makes me feel so powerful 👑✨',
      ),
      mood: 'Feeling nostalgic 👑',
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
      musicPost: MusicPost(
        title: 'Bam Bam',
        artist: 'Camila Cabello ft. Ed Sheeran',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b2735f53c0dbe5190c6c44d9markers',
        streamingService: 'spotify',
        stats: TrackStats(
          listenerCount: 67000,
          likeCount: 4200,
          genres: ['Pop', 'Latin'],
          duration: const Duration(minutes: 3, seconds: 26),
          energy: 'high',
        ),
        postedAt: DateTime.now().subtract(const Duration(minutes: 45)),
        postType: 'recommendation',
        message: 'This collaboration with Ed was so special to make! Hope you love it as much as we do 💕',
      ),
      mood: 'Grateful for amazing collaborations! 🎵',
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

    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _filterOverlay?.remove();
    _albumArtController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  List<MapUser> get _filteredUsers {
    // Primeiro filtra apenas usuários que têm conteúdo ativo (ouvindo ou postaram)
    final activeUsers = _users.where((user) {
      if (user.musicPost != null) {
        // Se é um post musical, considera ativo se foi postado nas últimas 24 horas
        final timeSincePost = DateTime.now().difference(user.musicPost!.postedAt);
        return timeSincePost <= const Duration(hours: 24);
      } else if (user.currentTrack != null) {
        // Se está ouvindo música, considera ativo se começou há menos de 10 minutos
        final songProgress = DateTime.now().difference(user.currentTrack!.startedPlaying);
        return songProgress <= const Duration(minutes: 10);
      }
      return false;
    }).toList();

    // Aplica o filtro principal (Following/Popular)
    if (_currentFilter == 'Following') {
      // No Following, mostra todos que o usuário segue (verificados ou não)
      return activeUsers.where((user) => _userService.isFollowing(user.id)).toList();
    }

    // Para Popular, primeiro remove os que já seguimos
    final unfollowedUsers = activeUsers.where((user) => !_userService.isFollowing(user.id)).toList();
    
    // Depois aplica o filtro da tab selecionada
    if (_tabController.index == 0) {
      // Network - apenas usuários não verificados que ainda não seguimos
      return unfollowedUsers.where((user) => !_isVerified(user)).toList();
    } else {
      // Verified - apenas artistas verificados que ainda não seguimos
      return unfollowedUsers.where((user) => _isVerified(user)).toList();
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

    _filterOverlay = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              onTap: _hideFilterMenu,
              behavior: HitTestBehavior.opaque,
              child: Container(
                color: Colors.black.withAlpha((0.1 * 255).round()),
              ),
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
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primary.withAlpha((0.1 * 255).round()),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha((0.1 * 255).round()),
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
                                  : Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                option.label,
                                style: TextStyle(
                                  color: _currentFilter == option.id
                                      ? AppColors.primary
                                      : Theme.of(context).textTheme.bodyLarge?.color,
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

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  String _getTimeAgo(DateTime dateTime) {
    final difference = DateTime.now().difference(dateTime);
    if (difference.inMinutes < 1) {
      return 'Agora';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}min';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else {
      return '${difference.inDays}d';
    }
  }

  String _getStreamingEmoji(String service) {
    switch (service.toLowerCase()) {
      case 'spotify':
        return '🟢'; // Verde do Spotify
      case 'apple music':
        return '🔴'; // Vermelho da Apple Music
      case 'youtube':
        return '🔴'; // Vermelho do YouTube
      case 'tidal':
        return '⚫'; // Preto do Tidal
      default:
        return '🎵';
    }
  }

  Widget _buildMusicCard(MapUser user) {
    final isVerified = _isVerified(user);
    
    // Determina se é um post ou track atual
    final bool isPost = user.musicPost != null;
    final String title = isPost ? user.musicPost!.title : (user.currentTrack?.title ?? 'Unknown');
    final String artist = isPost ? user.musicPost!.artist : (user.currentTrack?.artist ?? 'Unknown Artist');
    final String? albumArt = isPost ? user.musicPost!.albumArt : user.currentTrack?.albumArt;
    final String streamingService = isPost ? user.musicPost!.streamingService : (user.currentTrack?.streamingService ?? 'spotify');
    final TrackStats stats = isPost ? user.musicPost!.stats : (user.currentTrack?.stats ?? TrackStats(
      listenerCount: 0,
      likeCount: 0,
      genres: ['Unknown'],
      duration: const Duration(minutes: 3),
      energy: 'medium',
    ));
    final DateTime timestamp = isPost ? user.musicPost!.postedAt : (user.currentTrack?.startedPlaying ?? DateTime.now());

    // Calcula progresso para tracks ou tempo desde post
    double? progress;
    if (!isPost && user.currentTrack != null) {
      final songProgress = DateTime.now().difference(user.currentTrack!.startedPlaying);
      final songDuration = user.currentTrack!.stats.duration;
      progress = songProgress.inMilliseconds / songDuration.inMilliseconds;
    }

    return Card(
      color: Theme.of(context).cardColor,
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
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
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
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodyLarge?.color,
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
                            style: TextStyle(
                              color: Theme.of(context).brightness == Brightness.dark 
                                  ? AppColors.textLight 
                                  : AppColors.lightTextLight,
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
                        : Theme.of(context).iconTheme.color,
                  ),
                  onPressed: () {
                    setState(() {
                      _userService.toggleFollow(user.id);
                    });
                  },
                ),
              ],
            ),
            
            // Post type indicator (só para posts)
            if (isPost) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha((0.1 * 255).round()),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getPostTypeIcon(user.musicPost!.postType),
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _getPostTypeLabel(user.musicPost!.postType),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            // Streaming service and time
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  Text(
                    _getStreamingEmoji(streamingService),
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    streamingService.toUpperCase(),
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark 
                          ? AppColors.textLight 
                          : AppColors.lightTextLight,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Icon(
                    Icons.schedule,
                    size: 14,
                    color: Theme.of(context).brightness == Brightness.dark 
                        ? AppColors.textLight 
                        : AppColors.lightTextLight,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _getTimeAgo(timestamp),
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark 
                          ? AppColors.textLight 
                          : AppColors.lightTextLight,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Album art and track info
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Album art with rotation animation (só para tracks)
                AnimatedBuilder(
                  animation: _albumArtAnimation,
                  builder: (context, child) {
                    return Transform.rotate(
                      angle: !isPost ? _albumArtAnimation.value : 0, // Só roda se não for post
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: NetworkImage(albumArt ?? 'https://via.placeholder.com/80'),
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
                        title,
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        artist,
                        style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark 
                              ? AppColors.textLight 
                              : AppColors.lightTextLight,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Progress bar (só para tracks) ou duração (para posts)
                      if (!isPost && progress != null) ...[
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: LinearProgressIndicator(
                                value: progress,
                                backgroundColor: AppColors.primary.withAlpha((0.1 * 255).round()),
                                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                                minHeight: 3,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  _formatDuration(DateTime.now().difference(user.currentTrack!.startedPlaying)),
                                  style: const TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  _formatDuration(stats.duration),
                                  style: TextStyle(
                                    color: Theme.of(context).brightness == Brightness.dark 
                                        ? AppColors.textLight 
                                        : AppColors.lightTextLight,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ] else ...[
                        // Para posts, mostra apenas a duração
                        Text(
                          _formatDuration(stats.duration),
                          style: TextStyle(
                            color: Theme.of(context).brightness == Brightness.dark 
                                ? AppColors.textLight 
                                : AppColors.lightTextLight,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            
            // Mensagem do post (só para posts)
            if (isPost && user.musicPost!.message != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  user.musicPost!.message!,
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                    fontSize: 14,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
            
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
            Icon(
              icon, 
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark 
                    ? AppColors.textLight 
                    : AppColors.lightTextLight,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOptionsMenu(BuildContext context, MapUser user) {
    final String streamingService = user.musicPost?.streamingService ?? user.currentTrack?.streamingService ?? 'spotify';
    final service = _getStreamingService(streamingService);
    final isFollowing = _userService.isFollowing(user.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      isScrollControlled: true,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 32,
            height: 4,
            decoration: BoxDecoration(
              color: (isDark ? AppColors.textLight : AppColors.lightTextLight).withAlpha((0.2 * 255).round()),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          // User info
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                // Profile image
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundImage: NetworkImage(user.profileImage ?? 'https://via.placeholder.com/48'),
                    ),
                    if (_isVerified(user))
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(2),
                          child: const Icon(
                            Icons.verified,
                            color: AppColors.primary,
                            size: 16,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                // User info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            user.name,
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (_isVerified(user))
                            const Padding(
                              padding: EdgeInsets.only(left: 4),
                              child: Icon(
                                Icons.verified,
                                color: AppColors.primary,
                                size: 16,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '@${user.username.toLowerCase().replaceAll('@', '')}',
                        style: TextStyle(
                          color: isDark ? AppColors.textLight : AppColors.lightTextLight,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Current track/post
          Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.primary.withAlpha((0.1 * 255).round()),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                // Album art
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.network(
                    (user.musicPost?.albumArt ?? user.currentTrack?.albumArt) ?? 'https://via.placeholder.com/40',
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                // Track info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (user.musicPost?.title ?? user.currentTrack?.title) ?? 'Unknown',
                        style: TextStyle(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        (user.musicPost?.artist ?? user.currentTrack?.artist) ?? 'Unknown Artist',
                        style: TextStyle(
                          color: isDark ? AppColors.textLight : AppColors.lightTextLight,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                // Streaming service icon
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: service.color.withAlpha((0.1 * 255).round()),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    service.icon,
                    color: service.color,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
          // Actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                // Follow
                _buildMenuButton(
                  icon: isFollowing ? Icons.person_remove_outlined : Icons.person_add_outlined,
                  iconColor: isFollowing ? AppColors.primary : Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.text,
                  label: isFollowing ? 'Unfollow' : 'Follow',
                  onTap: () {
                    setState(() {
                      _userService.toggleFollow(user.id);
                    });
                    Navigator.pop(context);
                  },
                ),
                // Open in streaming service
                _buildMenuButton(
                  icon: service.icon,
                  iconColor: service.color,
                  label: 'Open in ${service.name}',
                  onTap: () {
                    Navigator.pop(context);
                    if (user.currentTrack != null) {
                      _openInStreamingService(user.currentTrack!);
                    }
                  },
                ),
                // Add to Playlist
                _buildMenuButton(
                  icon: Icons.playlist_add,
                  iconColor: Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.text,
                  label: 'Add to Playlist',
                  onTap: () {
                    Navigator.pop(context);
                    _userService.showPlaylistSelector(context, user);
                  },
                ),
                // Share
                _buildMenuButton(
                  icon: Icons.share_outlined,
                  iconColor: Theme.of(context).textTheme.bodyLarge?.color ?? AppColors.text,
                  label: 'Share',
                  onTap: () {
                    Navigator.pop(context);
                    _userService.shareTrack(context, user);
                  },
                ),
                const SizedBox(height: 8),
                Divider(
                  color: isDark ? AppColors.textLight : AppColors.lightTextLight,
                  height: 1,
                  indent: 0,
                  endIndent: 0,
                ),
                const SizedBox(height: 8),
                // Report
                _buildMenuButton(
                  icon: Icons.block,
                  iconColor: const Color(0xFFFF3B30),
                  label: 'Report',
                  onTap: () {
                    Navigator.pop(context);
                    _userService.showReportDialog(context, user);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
    );
  }

  Widget _buildMenuButton({
    required IconData icon,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconColor.withAlpha((0.1 * 255).round()),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: label == 'Report' 
                    ? const Color(0xFFFF3B30) 
                    : Theme.of(context).textTheme.bodyLarge?.color,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  StreamingService _getStreamingService(String service) {
    switch (service.toLowerCase()) {
      case 'spotify':
        return StreamingService(
          name: 'Spotify',
          icon: Icons.music_note,
          color: const Color(0xFF1DB954),
          scheme: 'spotify:track:',
        );
      case 'apple music':
        return StreamingService(
          name: 'Apple Music',
          icon: Icons.music_note,
          color: const Color(0xFFFC3C44),
          scheme: 'music://music.apple.com/track/',
        );
      case 'youtube':
        return StreamingService(
          name: 'YouTube Music',
          icon: Icons.play_circle_outline,
          color: const Color(0xFFFF0000),
          scheme: 'https://music.youtube.com/watch?v=',
        );
      case 'tidal':
        return StreamingService(
          name: 'Tidal',
          icon: Icons.music_note,
          color: Colors.black,
          scheme: 'tidal://track/',
        );
      default:
        return StreamingService(
          name: 'Music',
          icon: Icons.music_note,
          color: AppColors.primary,
          scheme: '',
        );
    }
  }

  Future<void> _openInStreamingService(CurrentTrack track) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final service = _getStreamingService(track.streamingService);
    
    try {
      // Em produção, usaríamos a API do serviço para buscar o ID correto da música
      final url = '${service.scheme}123';

      // Em produção, usaríamos url_launcher para abrir o app
      debugPrint('Opening $url');
      
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Text('Opening in ${service.name}...'),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Text('Could not open streaming service'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredUsers = _filteredUsers;
    final currentOption = _filterOptions.firstWhere((o) => o.id == _currentFilter);
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                          color: Theme.of(context).cardColor,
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
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => Navigator.pushNamed(context, '/settings'),
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ],
              ),
            ),

            // Tabs (só mostra se não estiver no Following)
            if (_currentFilter != 'Following')
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                height: 48,
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.primary.withAlpha((0.1 * 255).round()),
                    width: 1,
                  ),
                ),
                child: TabBar(
                  controller: _tabController,
                  onTap: (index) => setState(() {}),
                  labelColor: Theme.of(context).textTheme.bodyLarge?.color,
                  unselectedLabelColor: isDark ? AppColors.textLight : AppColors.lightTextLight,
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    color: AppColors.primary.withAlpha((0.1 * 255).round()),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  splashFactory: NoSplash.splashFactory,
                  overlayColor: WidgetStateProperty.all(Colors.transparent),
                  labelStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                  tabs: [
                    Tab(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(
                          color: _tabController.index == 0
                              ? AppColors.primary
                              : (isDark ? AppColors.textLight : AppColors.lightTextLight),
                          fontSize: 14,
                          fontWeight: _tabController.index == 0
                              ? FontWeight.w500
                              : FontWeight.w400,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.explore_outlined,
                              size: 18,
                              color: _tabController.index == 0
                                  ? AppColors.primary
                                  : (isDark ? AppColors.textLight : AppColors.lightTextLight),
                            ),
                            const SizedBox(width: 6),
                            const Text('Network'),
                          ],
                        ),
                      ),
                    ),
                    Tab(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(
                          color: _tabController.index == 1
                              ? AppColors.primary
                              : (isDark ? AppColors.textLight : AppColors.lightTextLight),
                          fontSize: 14,
                          fontWeight: _tabController.index == 1
                              ? FontWeight.w500
                              : FontWeight.w400,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_outlined,
                              size: 18,
                              color: _tabController.index == 1
                                  ? AppColors.primary
                                  : (isDark ? AppColors.textLight : AppColors.lightTextLight),
                            ),
                            const SizedBox(width: 6),
                            const Text('Verified'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // Feed
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: filteredUsers.isEmpty
                  ? Center(
                      key: ValueKey('empty-$_currentFilter-$_tabController.index'),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _currentFilter == 'Following'
                                ? currentOption.icon
                                : _tabController.index == 0
                                    ? Icons.explore_outlined
                                    : Icons.verified_outlined,
                            size: 48,
                            color: Theme.of(context).brightness == Brightness.dark 
                                ? AppColors.textLight 
                                : AppColors.lightTextLight,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Nothing here yet',
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _getEmptyStateMessage(_currentFilter),
                            style: TextStyle(
                              color: Theme.of(context).brightness == Brightness.dark 
                                  ? AppColors.textLight 
                                  : AppColors.lightTextLight,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      key: ValueKey('list-$_currentFilter-$_tabController.index'),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: filteredUsers.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final user = filteredUsers[index];
                        return TrackVisibilityDetector(
                          trackId: user.id,
                          audioUrl: 'https://example.com/audio/${(user.musicPost?.title ?? user.currentTrack?.title) ?? 'unknown'}.mp3',
                          child: _buildMusicCard(user),
                        );
                      },
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getEmptyStateMessage(String filter) {
    if (filter == 'Following') {
      return 'Start following people to see their music here!\nExplore other filters to find new people.';
    }

    if (_tabController.index == 0) {
      return 'No one is listening to music right now.\nCheck back in a moment!';
    } else {
      return 'No verified artists are sharing music right now.\nCheck back later!';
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

  IconData _getPostTypeIcon(String postType) {
    switch (postType) {
      case 'new_release':
        return Icons.fiber_new;
      case 'recommendation':
        return Icons.recommend;
      case 'throwback':
        return Icons.history;
      default:
        return Icons.music_note;
    }
  }

  String _getPostTypeLabel(String postType) {
    switch (postType) {
      case 'new_release':
        return 'New Release';
      case 'recommendation':
        return 'Recommendation';
      case 'throwback':
        return 'Throwback';
      default:
        return 'Music Post';
    }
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

class StreamingService {
  final String name;
  final IconData icon;
  final Color color;
  final String scheme;

  const StreamingService({
    required this.name,
    required this.icon,
    required this.color,
    required this.scheme,
  });
} 