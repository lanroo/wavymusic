import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../components/cards/music_bubble.dart';
import '../../models/map_user.dart';
import '../../theme/colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  String? _selectedUserId;
  final Set<Marker> _markers = {};
  
  // Localização inicial (será atualizada com a localização real do usuário)
  static const LatLng _defaultLocation = LatLng(-23.5505, -46.6333); // São Paulo
  LatLng _currentLocation = _defaultLocation;

  // Exemplo de usuários para demonstração
  final List<MapUser> _users = [
    MapUser(
      id: '1',
      name: 'Maria',
      location: LatLng(-23.5505, -46.6333),
      currentTrack: CurrentTrack(
        title: 'Envolver',
        artist: 'Anitta',
        streamingService: 'Spotify',
      ),
      mood: 'Animada 💃',
    ),
    MapUser(
      id: '2',
      name: 'João',
      location: LatLng(-23.5515, -46.6343),
      currentTrack: CurrentTrack(
        title: 'Chico',
        artist: 'Luísa Sonza',
        streamingService: 'Apple Music',
      ),
      mood: 'Apaixonado ❤️',
    ),
    MapUser(
      id: '3',
      name: 'Ana',
      location: LatLng(-23.5495, -46.6323),
      currentTrack: CurrentTrack(
        title: 'Mil Veces',
        artist: 'Lagum',
        streamingService: 'Spotify',
      ),
      mood: 'Relaxada 😌',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
    _updateMarkers();
  }

  Future<void> _requestLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return;
    }

    // Get current location
    final position = await Geolocator.getCurrentPosition();
    setState(() {
      _currentLocation = LatLng(position.latitude, position.longitude);
    });
    _animateToCurrentLocation();
  }

  Future<void> _animateToCurrentLocation() async {
    final controller = await _controller.future;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: _currentLocation,
          zoom: 15,
        ),
      ),
    );
  }

  void _updateMarkers() {
    setState(() {
      _markers.clear();
      for (final user in _users) {
        _markers.add(
          Marker(
            markerId: MarkerId(user.id),
            position: user.location,
            onTap: () => _onMarkerTapped(user.id),
          ),
        );
      }
    });
  }

  void _onMarkerTapped(String userId) {
    setState(() {
      _selectedUserId = _selectedUserId == userId ? null : userId;
    });
  }

  Future<void> _onMapCreated(GoogleMapController controller) async {
    _controller.complete(controller);
    
    try {
      // Carrega e aplica o estilo do mapa
      // ignore: deprecated_member_use
      await controller.setMapStyle(
        await rootBundle.loadString('assets/map_style.json'),
      );
    } catch (e) {
      debugPrint('Erro ao aplicar estilo do mapa: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentLocation,
              zoom: 15,
            ),
            onMapCreated: _onMapCreated,
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),
          // Balões de música
          ..._users.map((user) {
            if (_selectedUserId == user.id) {
              return Positioned(
                bottom: 100,
                left: 20,
                right: 20,
                child: MusicBubble(
                  user: user,
                  isExpanded: true,
                  onTap: () => _onMarkerTapped(user.id),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
          // Botão de localização
          Positioned(
            right: 16,
            bottom: 16,
            child: FloatingActionButton(
              onPressed: _animateToCurrentLocation,
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.my_location, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
} 