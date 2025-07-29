import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../../models/map_user.dart';
import '../../models/music_event.dart';
import '../../services/events_service.dart';
import '../../theme/colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final MapController _mapController = MapController();
  final EventsService _eventsService = EventsService();
  String? _selectedUserId;
  String? _selectedEventId;
  String? _errorMessage;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool _showEvents = true;
  
  static const LatLng _defaultLocation = LatLng(-23.5505, -46.6333); 
  LatLng _currentLocation = _defaultLocation;
  List<MusicEvent> _nearbyEvents = [];

  final List<MapUser> _nearbyUsers = [
    MapUser(
      id: '1',
      name: 'Maria',
      username: '@mariamusic',
      profileImage: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=150',
      location: LatLng(-23.5505, -46.6333),
      currentTrack: CurrentTrack(
        title: 'Envolver',
        artist: 'Anitta',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273d86e3d01f44419fc41451416',
        streamingService: 'Spotify',
        stats: TrackStats(
          listenerCount: 1243,
          likeCount: 856,
          genres: ['Pop', 'Latin Pop'],
          duration: const Duration(minutes: 3, seconds: 14),
          energy: 'High',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 2)),
      ),
      mood: 'Animada 💃',
      stats: UserStats(
        followers: 1234,
        following: 891,
        totalPlays: 15678,
        topGenres: ['Pop', 'Latin', 'Dance'],
        currentStreak: '5 days',
      ),
    ),
    MapUser(
      id: '2',
      name: 'João',
      username: '@joaovibes',
      profileImage: 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150',
      location: LatLng(-23.5515, -46.6343),
      currentTrack: CurrentTrack(
        title: 'Chico',
        artist: 'Luísa Sonza',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273c0c5617f2f4b0d9c88c3c66c',
        streamingService: 'Apple Music',
        stats: TrackStats(
          listenerCount: 987,
          likeCount: 654,
          genres: ['Pop', 'MPB'],
          duration: const Duration(minutes: 2, seconds: 58),
          energy: 'Medium',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
      mood: 'Apaixonado ❤️',
      stats: UserStats(
        followers: 2345,
        following: 1123,
        totalPlays: 23456,
        topGenres: ['MPB', 'Pop', 'Rock'],
        currentStreak: '3 days',
      ),
    ),
    MapUser(
      id: '3',
      name: 'Ana',
      username: '@anagroove',
      profileImage: 'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150',
      location: LatLng(-23.5495, -46.6323),
      currentTrack: CurrentTrack(
        title: 'Mil Veces',
        artist: 'Lagum',
        albumArt: 'https://i.scdn.co/image/ab67616d0000b273c0d048d8f4a72b0e986d4832',
        streamingService: 'Spotify',
        stats: TrackStats(
          listenerCount: 765,
          likeCount: 432,
          genres: ['Indie', 'Rock'],
          duration: const Duration(minutes: 3, seconds: 45),
          energy: 'Chill',
        ),
        startedPlaying: DateTime.now().subtract(const Duration(minutes: 8)),
      ),
      mood: 'Relaxada 😌',
      stats: UserStats(
        followers: 3456,
        following: 2345,
        totalPlays: 34567,
        topGenres: ['Indie', 'Alternative', 'Rock'],
        currentStreak: '7 days',
      ),
    ),
  ];

  @override
  void initState() {
    super.initState();
    debugPrint('HomeScreen - initState');
    
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    _pulseController.repeat(reverse: true);
    
    _requestLocationPermission();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _requestLocationPermission() async {
    debugPrint('HomeScreen - Solicitando permissão de localização');
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      debugPrint('HomeScreen - Serviço de localização habilitado: $serviceEnabled');
      
      if (!serviceEnabled) {
        setState(() {
          _errorMessage = 'Serviços de localização estão desativados';
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      debugPrint('HomeScreen - Permissão atual: $permission');
      
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        debugPrint('HomeScreen - Nova permissão após solicitação: $permission');
        
        if (permission == LocationPermission.denied) {
          setState(() {
            _errorMessage = 'Permissão de localização negada';
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _errorMessage = 'Permissão de localização negada permanentemente';
        });
        return;
      }

      // Get current location
      debugPrint('HomeScreen - Obtendo localização atual');
      final position = await Geolocator.getCurrentPosition();
      debugPrint('HomeScreen - Localização obtida: ${position.latitude}, ${position.longitude}');
      
      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
        _errorMessage = null;
      });
      
      _animateToCurrentLocation();
      _loadNearbyEvents();
    } catch (e) {
      debugPrint('HomeScreen - Erro ao obter localização: $e');
      setState(() {
        _errorMessage = 'Erro ao obter localização: $e';
      });
    }
  }

  void _loadNearbyEvents() {
    setState(() {
      _nearbyEvents = _eventsService.getEventsNearLocation(_currentLocation, radiusKm: 10.0);
    });
    debugPrint('HomeScreen - Eventos carregados: ${_nearbyEvents.length}');
  }

  void _onEventTapped(String eventId) {
    setState(() {
      _selectedEventId = eventId;
      _selectedUserId = null;
    });
    final selectedEvent = _nearbyEvents.firstWhere((event) => event.id == eventId);
    _mapController.move(selectedEvent.location, 15);
    debugPrint('HomeScreen - Evento selecionado: ${selectedEvent.title}');
  }

  void _closeEventBubble() {
    setState(() {
      _selectedEventId = null;
    });
  }

  void _animateToCurrentLocation() {
    try {
      debugPrint('HomeScreen - Animando para localização: $_currentLocation');
      _mapController.move(_currentLocation, 15);
      debugPrint('HomeScreen - Animação concluída');
    } catch (e) {
      debugPrint('HomeScreen - Erro ao animar mapa: $e');
    }
  }

  void _onMarkerTapped(String userId) {
    setState(() {
      _selectedUserId = userId;
      _selectedEventId = null;
    });
    final selectedUser = _nearbyUsers.firstWhere((u) => u.id == userId);
    _mapController.move(selectedUser.location, 15);
    debugPrint('HomeScreen - Usuário selecionado: ${selectedUser.name}');
  }

  void _closeUserBubble() {
    setState(() {
      _selectedUserId = null;
    });
  }

  Widget _buildMusicBubble(MapUser user) {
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

    return Container(
      width: 300,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cabeçalho com foto e nome
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(user.profileImage!),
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
                        // Indicador de post se for um post musical
                        if (isPost) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha((0.2 * 255).round()),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: Text(
                              _getPostTypeLabel(user.musicPost!.postType),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      user.username,
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark 
                            ? AppColors.textLight 
                            : AppColors.lightTextLight,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.close, 
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? AppColors.textLight 
                      : AppColors.lightTextLight,
                ),
                onPressed: _closeUserBubble,
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Capa do álbum
          if (albumArt != null)
            Container(
              width: double.infinity,
              height: 150,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: NetworkImage(albumArt),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          const SizedBox(height: 16),
          // Informações da música
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _getStreamingColor(streamingService)
                      .withAlpha((0.1 * 255).round()),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  streamingService,
                  style: TextStyle(
                    color: _getStreamingColor(streamingService),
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
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.graphic_eq,
                      color: AppColors.primary,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      stats.energy,
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge?.color,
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
            title,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyLarge?.color,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          Text(
            artist,
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark 
                  ? AppColors.textLight 
                  : AppColors.lightTextLight,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          // Estatísticas
          Row(
            children: [
              _buildStatButton(
                Icons.favorite_border,
                stats.likeCount.toString(),
              ),
              const SizedBox(width: 24),
              _buildStatButton(
                Icons.headphones,
                stats.listenerCount.toString(),
              ),
              const SizedBox(width: 24),
              _buildStatButton(
                Icons.share,
                'Share',
              ),
              const Spacer(),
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
        ],
      ),
    );
  }

  Widget _buildStatButton(IconData icon, String label) {
    return Row(
      children: [
        Icon(
          icon, 
          color: Theme.of(context).brightness == Brightness.dark 
              ? AppColors.textLight 
              : AppColors.lightTextLight, 
          size: 20
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: Theme.of(context).brightness == Brightness.dark 
                ? AppColors.textLight 
                : AppColors.lightTextLight,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildEventBubble(MusicEvent event) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header com título e botão fechar
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          event.type.icon,
                          style: const TextStyle(fontSize: 24),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          event.type.displayName,
                          style: TextStyle(
                            color: _getEventColor(event),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (event.isLive)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: const Text(
                              'AO VIVO',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.venue,
                      style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.dark 
                            ? AppColors.textLight 
                            : AppColors.lightTextLight,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.close, 
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? AppColors.textLight 
                      : AppColors.lightTextLight,
                ),
                onPressed: _closeEventBubble,
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Imagem do evento
          if (event.imageUrl != null)
            Container(
              width: double.infinity,
              height: 150,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: DecorationImage(
                  image: NetworkImage(event.imageUrl!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          const SizedBox(height: 16),
          
          // Título e artistas
          Text(
            event.title,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyLarge?.color,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            event.artists.join(', '),
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark 
                  ? AppColors.textLight 
                  : AppColors.lightTextLight,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          
          // Informações do evento
          Row(
            children: [
              Icon(
                Icons.access_time,
                size: 16,
                color: Theme.of(context).brightness == Brightness.dark 
                    ? AppColors.textLight 
                    : AppColors.lightTextLight,
              ),
              const SizedBox(width: 4),
              Text(
                event.timeUntilStartFormatted,
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? AppColors.textLight 
                      : AppColors.lightTextLight,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 16),
              Icon(
                Icons.location_on,
                size: 16,
                color: Theme.of(context).brightness == Brightness.dark 
                    ? AppColors.textLight 
                    : AppColors.lightTextLight,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  event.address,
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark 
                        ? AppColors.textLight 
                        : AppColors.lightTextLight,
                    fontSize: 14,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Estatísticas e preço
          Row(
            children: [
              Text(
                event.formattedPrice,
                style: TextStyle(
                  color: event.ticketPrice == 0 ? Colors.green : AppColors.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                '${event.attendees}/${event.capacity}',
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? AppColors.textLight 
                      : AppColors.lightTextLight,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Icon(
                    Icons.star,
                    size: 16,
                    color: Colors.amber,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    event.rating.toString(),
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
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

  String _getPostTypeLabel(String postType) {
    switch (postType) {
      case 'new_release':
        return 'NEW';
      case 'recommendation':
        return 'REC';
      case 'throwback':
        return 'TBT';
      default:
        return 'POST';
    }
  }

  Color _getEventColor(MusicEvent event) {
    if (event.isLive) {
      return Colors.red;
    }
    
    switch (event.type) {
      case EventType.concert:
        return Colors.purple;
      case EventType.festival:
        return Colors.orange;
      case EventType.clubNight:
        return Colors.pink;
      case EventType.openMic:
        return Colors.blue;
      case EventType.listeningParty:
        return Colors.green;
      case EventType.releaseParty:
        return Colors.amber;
      case EventType.acoustic:
        return Colors.brown;
      case EventType.djSet:
        return Colors.indigo;
      case EventType.karaoke:
        return Colors.cyan;
      case EventType.battle:
        return Colors.deepOrange;
      case EventType.workshop:
        return Colors.teal;
      case EventType.meetup:
        return Colors.lime;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mapOverlayColor = isDark ? AppColors.primary.withAlpha(20) : AppColors.primary.withAlpha(10);
    final markerBorderColor = isDark ? Colors.white : Colors.black;
    final markerShadowColor = isDark ? Colors.black.withAlpha(100) : Colors.grey.withAlpha(100);

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentLocation,
              initialZoom: 15.0,
              maxZoom: 18.0,
              minZoom: 5.0,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.wavy',
                tileBuilder: (context, widget, tile) {
                  return ColorFiltered(
                    colorFilter: ColorFilter.matrix(isDark ? [
                      0.9, 0.1, 0.3, 0, 50,   
                      0.1, 0.8, 0.2, 0, 30,  
                      0.2, 0.1, 0.9, 0, 50,   
                      0,   0,   0,   1, 0,   
                    ] : [
                      1, 0, 0, 0, 0,   
                      0, 1, 0, 0, 0,  
                      0, 0, 1, 0, 0,   
                      0, 0, 0, 1, 0,   
                    ]),
                    child: widget,
                  );
                },
              ),             
              Container(
                color: mapOverlayColor,
              ),
              
              MarkerLayer(
                markers: [
                  // Current location marker
                  Marker(
                    point: _currentLocation,
                    child: Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary.withAlpha(200),
                            AppColors.primary,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(color: markerBorderColor, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: markerShadowColor,
                            blurRadius: 15,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.my_location,
                        color: markerBorderColor,
                        size: 24,
                      ),
                    ),
                  ),
                  
                  // User markers
                  ..._nearbyUsers.map((user) => Marker(
                    point: user.location,
                    child: AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _pulseAnimation.value,
                          child: GestureDetector(
                            onTap: () => _onMarkerTapped(user.id),
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.primary,
                                    AppColors.primary.withAlpha(200),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                shape: BoxShape.circle,
                                border: Border.all(color: markerBorderColor, width: 4),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withAlpha(150),
                                    blurRadius: 20 * _pulseAnimation.value,
                                    spreadRadius: 5 * _pulseAnimation.value,
                                  ),
                                  BoxShadow(
                                    color: markerBorderColor.withAlpha(100),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Profile photo
                                  ClipOval(
                                    child: user.profileImage != null
                                        ? Image.network(
                                            user.profileImage!,
                                            width: 60,
                                            height: 60,
                                            fit: BoxFit.cover,
                                          )
                                        : Container(
                                            width: 60,
                                            height: 60,
                                            color: markerBorderColor.withAlpha(50),
                                            child: Icon(
                                              Icons.person,
                                              color: markerBorderColor,
                                              size: 30,
                                            ),
                                          ),
                                  ),
                                  // Gradient overlay
                                  Container(
                                    width: 60,
                                    height: 60,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.primary.withAlpha(100),
                                          AppColors.primary.withAlpha(150),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                    ),
                                  ),
                                  // Music icon
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: markerBorderColor, width: 2),
                                      ),
                                      child: Icon(
                                        Icons.music_note,
                                        color: markerBorderColor,
                                        size: 14,
                                      ),
                                    ),
                                  ),
                                  // Activity indicator
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: Colors.greenAccent,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: markerBorderColor, width: 2),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  )),
                  
                  // Event markers
                  if (_showEvents) 
                    ..._nearbyEvents.map((event) => Marker(
                      point: event.location,
                      child: GestureDetector(
                        onTap: () => _onEventTapped(event.id),
                        child: Container(
                          width: 45,
                          height: 45,
                          decoration: BoxDecoration(
                            color: _getEventColor(event),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: _getEventColor(event).withAlpha(100),
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Text(
                                event.type.icon,
                                style: const TextStyle(fontSize: 18),
                              ),
                              if (event.isLive)
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    )),
                ],
              ),
              
              // Selection effect
              if (_selectedUserId != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _nearbyUsers.firstWhere((u) => u.id == _selectedUserId).location,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary.withAlpha(150),
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          
          // Error message
          if (_errorMessage != null)
            Positioned(
              top: 50,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withAlpha((0.9 * 255).round()),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: markerBorderColor,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          
          // Music bubbles
          ..._nearbyUsers.map((user) {
            if (_selectedUserId == user.id) {
              return Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: _buildMusicBubble(user),
              );
            }
            return const SizedBox.shrink();
          }),

          // Event bubble
          if (_selectedEventId != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 16,
              child: _buildEventBubble(_nearbyEvents.firstWhere((e) => e.id == _selectedEventId)),
            ),
          
          // Control buttons
          Positioned(
            right: 16,
            bottom: 16,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Events toggle button
                FloatingActionButton(
                  heroTag: "events_toggle",
                  onPressed: () {
                    setState(() {
                      _showEvents = !_showEvents;
                    });
                  },
                  backgroundColor: _showEvents ? AppColors.primary : Colors.grey,
                  child: Icon(
                    Icons.event,
                    color: markerBorderColor,
                  ),
                ),
                const SizedBox(height: 12),
                // Location button
                FloatingActionButton(
                  heroTag: "location",
                  onPressed: _animateToCurrentLocation,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.my_location, color: markerBorderColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
} 