import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../models/music_event.dart';

class EventsService {
  static final EventsService _instance = EventsService._internal();
  factory EventsService() => _instance;
  EventsService._internal();

  // Mock data para demonstração
  final List<MusicEvent> _events = [
    MusicEvent(
      id: '1',
      title: 'Noite do Rock Nacional',
      description: 'Uma noite especial com o melhor do rock nacional, featuring bandas locais e artistas consagrados.',
      artists: ['Legião Urbana Cover', 'Capital Inicial Tribute'],
      venue: 'Rock Bar SP',
      address: 'Rua Augusta, 1234 - Vila Madalena',
      location: const LatLng(-23.5505, -46.6333),
      dateTime: DateTime.now().add(const Duration(hours: 2)),
      endDateTime: DateTime.now().add(const Duration(hours: 6)),
      ticketPrice: 45.0,
      ticketUrl: 'https://example.com/tickets/1',
      imageUrl: 'https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=400',
      genres: ['Rock', 'Nacional'],
      type: EventType.concert,
      status: EventStatus.fewTicketsLeft,
      capacity: 200,
      attendees: 180,
      rating: 4.7,
      tags: ['ao vivo', 'cover', 'clássicos'],
    ),
    MusicEvent(
      id: '2',
      title: 'Jazz & Wine Night',
      description: 'Uma experiência sofisticada combinando jazz contemporâneo com harmonização de vinhos.',
      artists: ['Quarteto Jazz SP', 'Maria Lucia (vocal)'],
      venue: 'Blue Note São Paulo',
      address: 'Av. Paulista, 2073 - Bela Vista',
      location: const LatLng(-23.5560, -46.6396),
      dateTime: DateTime.now().add(const Duration(days: 1)),
      endDateTime: DateTime.now().add(const Duration(days: 1, hours: 4)),
      ticketPrice: 80.0,
      ticketUrl: 'https://example.com/tickets/2',
      imageUrl: 'https://images.unsplash.com/photo-1415201364774-f6f0bb35f28f?w=400',
      genres: ['Jazz', 'Contemporary'],
      type: EventType.concert,
      status: EventStatus.scheduled,
      capacity: 150,
      attendees: 85,
      rating: 4.9,
      tags: ['sofisticado', 'harmonização', 'intimista'],
    ),
    MusicEvent(
      id: '3',
      title: 'Open Mic Night',
      description: 'Espaço aberto para novos talentos! Traga seu instrumento e se apresente.',
      artists: ['Vários Artistas'],
      venue: 'Café Cultural',
      address: 'Rua dos Pinheiros, 789 - Pinheiros',
      location: const LatLng(-23.5629, -46.6544),
      dateTime: DateTime.now().add(const Duration(hours: 4)),
      ticketPrice: 0.0,
      imageUrl: 'https://images.unsplash.com/photo-1516450360452-9312f5e86fc7?w=400',
      genres: ['Diversos'],
      type: EventType.openMic,
      status: EventStatus.scheduled,
      capacity: 80,
      attendees: 25,
      rating: 4.3,
      tags: ['novos talentos', 'participativo', 'comunidade'],
    ),
    MusicEvent(
      id: '4',
      title: 'Electronic Festival 2024',
      description: 'O maior festival de música eletrônica da cidade com DJs nacionais e internacionais.',
      artists: ['Alok', 'Vintage Culture', 'KVSH', 'Local DJ Collective'],
      venue: 'Complexo Anhembi',
      address: 'Av. Olavo Fontoura, 1209 - Santana',
      location: const LatLng(-23.5155, -46.6260),
      dateTime: DateTime.now().add(const Duration(days: 7)),
      endDateTime: DateTime.now().add(const Duration(days: 7, hours: 12)),
      ticketPrice: 150.0,
      ticketUrl: 'https://example.com/tickets/4',
      imageUrl: 'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=400',
      genres: ['Electronic', 'House', 'Techno'],
      type: EventType.festival,
      status: EventStatus.scheduled,
      capacity: 5000,
      attendees: 3200,
      rating: 4.8,
      tags: ['festival', 'DJs internacionais', 'mega evento'],
    ),
    MusicEvent(
      id: '5',
      title: 'Samba da Madrugada',
      description: 'Roda de samba tradicional com os melhores sambistas da cidade.',
      artists: ['Roda de Samba Paulista'],
      venue: 'Casa de Francisca',
      address: 'Rua da Consolação, 3558 - Cerqueira César',
      location: const LatLng(-23.5489, -46.6388),
      dateTime: DateTime.now().add(const Duration(minutes: 30)),
      status: EventStatus.live,
      ticketPrice: 25.0,
      imageUrl: 'https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?w=400',
      genres: ['Samba', 'MPB'],
      type: EventType.acoustic,
      capacity: 100,
      attendees: 95,
      rating: 4.6,
      tags: ['tradicional', 'roda de samba', 'autêntico'],
    ),
    MusicEvent(
      id: '6',
      title: 'Workshop: Produção Musical',
      description: 'Aprenda técnicas de produção musical com profissionais da indústria.',
      artists: ['Produtor Renomado', 'Sound Engineer SP'],
      venue: 'Estúdio Midas',
      address: 'Rua Teodoro Sampaio, 1020 - Pinheiros',
      location: const LatLng(-23.5540, -46.6892),
      dateTime: DateTime.now().add(const Duration(days: 3)),
      endDateTime: DateTime.now().add(const Duration(days: 3, hours: 8)),
      ticketPrice: 120.0,
      ticketUrl: 'https://example.com/tickets/6',
      imageUrl: 'https://images.unsplash.com/photo-1598488035139-bdbb2231ce04?w=400',
      genres: ['Educativo'],
      type: EventType.workshop,
      status: EventStatus.scheduled,
      capacity: 30,
      attendees: 18,
      rating: 4.9,
      tags: ['educativo', 'hands-on', 'networking'],
    ),
  ];

  List<MusicEvent> get allEvents => List.unmodifiable(_events);

  List<MusicEvent> getEventsNearLocation(LatLng location, {double radiusKm = 10.0}) {
    return _events.where((event) {
      final distanceInMeters = _calculateDistance(location, event.location);
      return distanceInMeters <= radiusKm * 1000;
    }).toList();
  }

  List<MusicEvent> getUpcomingEvents() {
    return _events.where((event) => event.isUpcoming).toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  List<MusicEvent> getLiveEvents() {
    return _events.where((event) => event.isLive).toList();
  }

  List<MusicEvent> getTodayEvents() {
    return _events.where((event) => event.isToday).toList();
  }

  List<MusicEvent> getEventsByGenre(String genre) {
    return _events.where((event) => 
      event.genres.any((g) => g.toLowerCase().contains(genre.toLowerCase()))).toList();
  }

  List<MusicEvent> getEventsByType(EventType type) {
    return _events.where((event) => event.type == type).toList();
  }

  List<MusicEvent> getFreeEvents() {
    return _events.where((event) => event.ticketPrice == null || event.ticketPrice == 0).toList();
  }

  MusicEvent? getEventById(String id) {
    try {
      return _events.firstWhere((event) => event.id == id);
    } catch (e) {
      return null;
    }
  }

  // Calcula distância entre dois pontos em metros
  double _calculateDistance(LatLng point1, LatLng point2) {
    const double earthRadius = 6371000; // metros
    
    final lat1Rad = point1.latitude * (3.14159265359 / 180);
    final lat2Rad = point2.latitude * (3.14159265359 / 180);
    final deltaLat = (point2.latitude - point1.latitude) * (3.14159265359 / 180);
    final deltaLng = (point2.longitude - point1.longitude) * (3.14159265359 / 180);

    final a = math.sin(deltaLat / 2) * math.sin(deltaLat / 2) +
        math.cos(lat1Rad) * math.cos(lat2Rad) *
        math.sin(deltaLng / 2) * math.sin(deltaLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  // Métodos para filtros avançados
  List<MusicEvent> filterEvents({
    List<String>? genres,
    List<EventType>? types,
    DateTimeRange? dateRange,
    double? maxPrice,
    bool? freeOnly,
    LatLng? nearLocation,
    double? radiusKm,
  }) {
    var filtered = _events.where((event) {
      // Filtro por gênero
      if (genres != null && genres.isNotEmpty) {
        final hasGenreMatch = event.genres.any((genre) => 
          genres.any((filter) => genre.toLowerCase().contains(filter.toLowerCase())));
        if (!hasGenreMatch) {
          return false;
        }
      }

      // Filtro por tipo
      if (types != null && types.isNotEmpty) {
        if (!types.contains(event.type)) {
          return false;
        }
      }

      // Filtro por data
      if (dateRange != null) {
        if (event.dateTime.isBefore(dateRange.start) || 
            event.dateTime.isAfter(dateRange.end)) {
          return false;
        }
      }

      // Filtro por preço
      if (freeOnly == true) {
        if (event.ticketPrice != null && event.ticketPrice! > 0) {
          return false;
        }
      } else if (maxPrice != null) {
        if (event.ticketPrice != null && event.ticketPrice! > maxPrice) {
          return false;
        }
      }

      // Filtro por localização
      if (nearLocation != null && radiusKm != null) {
        final distance = _calculateDistance(nearLocation, event.location);
        if (distance > radiusKm * 1000) {
          return false;
        }
      }

      return event.status.isActive;
    }).toList();

    // Ordenar por data
    filtered.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return filtered;
  }
} 