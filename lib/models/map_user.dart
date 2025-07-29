import 'package:latlong2/latlong.dart';

class MapUser {
  final String id;
  final String name;
  final String username;
  final String? profileImage;
  final LatLng location;
  final CurrentTrack currentTrack;
  final String mood;
  final UserStats stats;

  MapUser({
    required this.id,
    required this.name,
    required this.username,
    this.profileImage,
    required this.location,
    required this.currentTrack,
    required this.mood,
    required this.stats,
  });
}

class CurrentTrack {
  final String title;
  final String artist;
  final String? albumArt;
  final String streamingService;
  final TrackStats stats;
  final DateTime startedPlaying;

  CurrentTrack({
    required this.title,
    required this.artist,
    required this.albumArt,
    required this.streamingService,
    required this.stats,
    required this.startedPlaying,
  });
}

class UserStats {
  final int followers;
  final int following;
  final int totalPlays;
  final List<String> topGenres;
  final String currentStreak;

  UserStats({
    required this.followers,
    required this.following,
    required this.totalPlays,
    required this.topGenres,
    required this.currentStreak,
  });
}

class TrackStats {
  final int listenerCount;
  final int likeCount;
  final List<String> genres;
  final Duration duration;
  final String energy;

  TrackStats({
    required this.listenerCount,
    required this.likeCount,
    required this.genres,
    required this.duration,
    required this.energy,
  });
} 