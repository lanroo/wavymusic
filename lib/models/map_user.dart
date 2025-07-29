import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapUser {
  final String id;
  final String name;
  final String? profileImage;
  final LatLng location;
  final CurrentTrack? currentTrack;
  final String mood;

  const MapUser({
    required this.id,
    required this.name,
    this.profileImage,
    required this.location,
    this.currentTrack,
    required this.mood,
  });
}

class CurrentTrack {
  final String title;
  final String artist;
  final String? albumArt;
  final String streamingService;

  const CurrentTrack({
    required this.title,
    required this.artist,
    this.albumArt,
    required this.streamingService,
  });
} 