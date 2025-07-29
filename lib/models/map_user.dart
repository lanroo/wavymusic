import 'package:latlong2/latlong.dart';

class MapUser {
  final String id;
  final String name;
  final String? profileImage;
  final LatLng location;
  final CurrentTrack currentTrack;
  final String mood;

  MapUser({
    required this.id,
    required this.name,
    this.profileImage,
    required this.location,
    required this.currentTrack,
    required this.mood,
  });
}

class CurrentTrack {
  final String title;
  final String artist;
  final String? albumArt;
  final String streamingService;

  CurrentTrack({
    required this.title,
    required this.artist,
    this.albumArt,
    required this.streamingService,
  });
} 