import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

class ContinentData {
  final String name;
  final Color color;
  final List<List<LatLng>> polygons; // Múltiplos polígonos para continentes complexos

  ContinentData({
    required this.name,
    required this.color,
    required this.polygons,
  });

  static List<ContinentData> getRealContinents() {
    return [
      // AMÉRICA DO NORTE
      ContinentData(
        name: 'América do Norte',
        color: const Color(0xFF2d5016),
        polygons: [
          [
            // Contorno simplificado da América do Norte
            const LatLng(83.0, -30.0),   // Groenlândia Norte
            const LatLng(72.0, -8.0),    // Groenlândia Leste
            const LatLng(60.0, -40.0),   // Labrador
            const LatLng(70.0, -105.0),  // Arquipélago Ártico
            const LatLng(71.0, -156.0),  // Alasca Norte
            const LatLng(60.0, -165.0),  // Alasca Oeste
            const LatLng(55.0, -130.0),  // Alasca Sul
            const LatLng(49.0, -125.0),  // Costa Oeste Canadá
            const LatLng(48.0, -124.0),  // Washington
            const LatLng(42.0, -124.0),  // Oregon
            const LatLng(32.0, -117.0),  // Califórnia
            const LatLng(25.0, -109.0),  // Baja California
            const LatLng(14.0, -92.0),   // México Sul
            const LatLng(25.0, -97.0),   // Texas
            const LatLng(30.0, -87.0),   // Golfo do México
            const LatLng(25.0, -80.0),   // Flórida
            const LatLng(35.0, -75.0),   // Costa Leste
            const LatLng(45.0, -67.0),   // Maine
            const LatLng(47.0, -53.0),   // Terra Nova
            const LatLng(51.0, -57.0),   // Labrador
          ],
        ],
      ),

      // AMÉRICA DO SUL
      ContinentData(
        name: 'América do Sul',
        color: const Color(0xFF2d5016),
        polygons: [
          [
            const LatLng(12.0, -71.0),   // Venezuela
            const LatLng(5.0, -60.0),    // Guiana
            const LatLng(5.0, -34.0),    // Brasil Nordeste
            const LatLng(-5.0, -35.0),   // Brasil Leste
            const LatLng(-23.0, -43.0),  // Rio de Janeiro
            const LatLng(-34.0, -53.0),  // Rio Grande do Sul
            const LatLng(-35.0, -57.0),  // Uruguai
            const LatLng(-38.0, -57.0),  // Argentina Norte
            const LatLng(-54.0, -65.0),  // Patagônia
            const LatLng(-22.0, -68.0),  // Chile Norte
            const LatLng(-18.0, -70.0),  // Peru
            const LatLng(-2.0, -79.0),   // Equador
            const LatLng(1.0, -78.0),    // Colômbia
            const LatLng(12.0, -71.0),   // Venezuela (fecha)
          ],
        ],
      ),

      // EUROPA
      ContinentData(
        name: 'Europa',
        color: const Color(0xFF4a7c59),
        polygons: [
          [
            const LatLng(71.0, 25.0),    // Noruega Norte
            const LatLng(70.0, 28.0),    // Finlândia
            const LatLng(60.0, 27.0),    // Finlândia Sul
            const LatLng(59.0, 30.0),    // São Petersburgo
            const LatLng(45.0, 39.0),    // Rússia Oeste
            const LatLng(46.0, 30.0),    // Ucrânia
            const LatLng(44.0, 23.0),    // Romênia
            const LatLng(42.0, 19.0),    // Bálcãs
            const LatLng(37.0, 22.0),    // Grécia
            const LatLng(36.0, -5.0),    // Espanha Sul
            const LatLng(43.0, -9.0),    // Portugal/Espanha
            const LatLng(51.0, -4.0),    // Reino Unido
            const LatLng(60.0, -6.0),    // Escócia
            const LatLng(71.0, 8.0),     // Noruega Oeste
          ],
        ],
      ),

      // ÁFRICA
      ContinentData(
        name: 'África',
        color: const Color(0xFF8B4513),
        polygons: [
          [
            const LatLng(37.0, -6.0),    // Marrocos
            const LatLng(37.0, 10.0),    // Tunísia
            const LatLng(31.0, 25.0),    // Egito
            const LatLng(15.0, 36.0),    // Sudão
            const LatLng(15.0, 43.0),    // Chifre da África
            const LatLng(11.0, 51.0),    // Somália
            const LatLng(-26.0, 50.0),   // Madagascar (aproximado)
            const LatLng(-35.0, 20.0),   // África do Sul
            const LatLng(-17.0, 12.0),   // Angola
            const LatLng(6.0, 3.0),      // Golfo da Guiné
            const LatLng(15.0, -17.0),   // Senegal
            const LatLng(21.0, -17.0),   // Saara Oeste
          ],
        ],
      ),

      // ÁSIA
      ContinentData(
        name: 'Ásia',
        color: const Color(0xFF2F4F4F),
        polygons: [
          [
            const LatLng(77.0, 104.0),   // Sibéria Norte
            const LatLng(66.0, 170.0),   // Chukotka
            const LatLng(60.0, 166.0),   // Kamchatka
            const LatLng(50.0, 156.0),   // Sakhalin
            const LatLng(46.0, 142.0),   // Japão (aproximado)
            const LatLng(35.0, 139.0),   // Japão Central
            const LatLng(24.0, 121.0),   // Taiwan
            const LatLng(22.0, 114.0),   // Hong Kong
            const LatLng(1.0, 104.0),    // Singapura
            const LatLng(-8.0, 115.0),   // Indonésia
            const LatLng(6.0, 95.0),     // Sumatra
            const LatLng(13.0, 100.0),   // Tailândia
            const LatLng(22.0, 88.0),    // Bangladesh
            const LatLng(28.0, 77.0),    // Índia Norte
            const LatLng(8.0, 77.0),     // Índia Sul
            const LatLng(25.0, 67.0),    // Paquistão
            const LatLng(36.0, 59.0),    // Irã
            const LatLng(42.0, 44.0),    // Cáucaso
            const LatLng(55.0, 37.0),    // Moscou
            const LatLng(60.0, 30.0),    // São Petersburgo
            const LatLng(70.0, 40.0),    // Ártico Russo
          ],
        ],
      ),

      // OCEANIA
      ContinentData(
        name: 'Oceania',
        color: const Color(0xFF228B22),
        polygons: [
          [
            // Austrália
            const LatLng(-11.0, 142.0),  // Cabo York
            const LatLng(-28.0, 153.0),  // Costa Leste
            const LatLng(-37.0, 149.0),  // Melbourne
            const LatLng(-35.0, 117.0),  // Perth
            const LatLng(-20.0, 115.0),  // Costa Oeste
            const LatLng(-11.0, 130.0),  // Darwin
          ],
          [
            // Nova Zelândia
            const LatLng(-34.0, 173.0),  // Auckland
            const LatLng(-41.0, 174.0),  // Wellington
            const LatLng(-46.0, 167.0),  // Sul da NZ
            const LatLng(-40.0, 172.0),  // Canterbury
          ],
        ],
      ),

      // ANTÁRTIDA
      ContinentData(
        name: 'Antártida',
        color: const Color(0xFFE0E0E0),
        polygons: [
          [
            const LatLng(-60.0, -180.0),
            const LatLng(-60.0, -90.0),
            const LatLng(-60.0, 0.0),
            const LatLng(-60.0, 90.0),
            const LatLng(-60.0, 180.0),
            const LatLng(-85.0, 180.0),
            const LatLng(-85.0, 90.0),
            const LatLng(-85.0, 0.0),
            const LatLng(-85.0, -90.0),
            const LatLng(-85.0, -180.0),
          ],
        ],
      ),
    ];
  }
}

class MajorCity {
  final String name;
  final String country;
  final LatLng coordinates;
  final int population;
  final bool isCapital;

  MajorCity({
    required this.name,
    required this.country,
    required this.coordinates,
    required this.population,
    this.isCapital = false,
  });

  static List<MajorCity> getMajorCities() {
    return [
      // AMERICAS
      MajorCity(name: 'Nova York', country: 'EUA', coordinates: const LatLng(40.7128, -74.0060), population: 8336817),
      MajorCity(name: 'Los Angeles', country: 'EUA', coordinates: const LatLng(34.0522, -118.2437), population: 3979576),
      MajorCity(name: 'São Paulo', country: 'Brasil', coordinates: const LatLng(-23.5558, -46.6396), population: 12325232),
      MajorCity(name: 'Rio de Janeiro', country: 'Brasil', coordinates: const LatLng(-22.9068, -43.1729), population: 6748000),
      MajorCity(name: 'México City', country: 'México', coordinates: const LatLng(19.4326, -99.1332), population: 9209944, isCapital: true),
      MajorCity(name: 'Buenos Aires', country: 'Argentina', coordinates: const LatLng(-34.6037, -58.3816), population: 3075646, isCapital: true),

      // EUROPA
      MajorCity(name: 'Londres', country: 'Reino Unido', coordinates: const LatLng(51.5074, -0.1278), population: 9648110, isCapital: true),
      MajorCity(name: 'Paris', country: 'França', coordinates: const LatLng(48.8566, 2.3522), population: 2161000, isCapital: true),
      MajorCity(name: 'Madrid', country: 'Espanha', coordinates: const LatLng(40.4168, -3.7038), population: 3223334, isCapital: true),
      MajorCity(name: 'Roma', country: 'Itália', coordinates: const LatLng(41.9028, 12.4964), population: 2873000, isCapital: true),
      MajorCity(name: 'Berlim', country: 'Alemanha', coordinates: const LatLng(52.5200, 13.4050), population: 3669491, isCapital: true),
      MajorCity(name: 'Moscou', country: 'Rússia', coordinates: const LatLng(55.7558, 37.6173), population: 12506468, isCapital: true),

      // ÁSIA
      MajorCity(name: 'Tóquio', country: 'Japão', coordinates: const LatLng(35.6762, 139.6503), population: 37435191, isCapital: true),
      MajorCity(name: 'Shanghai', country: 'China', coordinates: const LatLng(31.2304, 121.4737), population: 24870895),
      MajorCity(name: 'Pequim', country: 'China', coordinates: const LatLng(39.9042, 116.4074), population: 21540000, isCapital: true),
      MajorCity(name: 'Mumbai', country: 'Índia', coordinates: const LatLng(19.0760, 72.8777), population: 20411274),
      MajorCity(name: 'Delhi', country: 'Índia', coordinates: const LatLng(28.7041, 77.1025), population: 32941000, isCapital: true),
      MajorCity(name: 'Seoul', country: 'Coreia do Sul', coordinates: const LatLng(37.5665, 126.9780), population: 9720846, isCapital: true),
      
      // ÁFRICA
      MajorCity(name: 'Cairo', country: 'Egito', coordinates: const LatLng(30.0444, 31.2357), population: 20484965, isCapital: true),
      MajorCity(name: 'Lagos', country: 'Nigéria', coordinates: const LatLng(6.5244, 3.3792), population: 15388000),
      MajorCity(name: 'Kinshasa', country: 'RD Congo', coordinates: const LatLng(-4.4419, 15.2663), population: 14970000, isCapital: true),
      MajorCity(name: 'Joanesburgo', country: 'África do Sul', coordinates: const LatLng(-26.2041, 28.0473), population: 5635127),

      // OCEANIA
      MajorCity(name: 'Sydney', country: 'Austrália', coordinates: const LatLng(-33.8688, 151.2093), population: 5312163),
      MajorCity(name: 'Melbourne', country: 'Austrália', coordinates: const LatLng(-37.8136, 144.9631), population: 5078193),
      MajorCity(name: 'Auckland', country: 'Nova Zelândia', coordinates: const LatLng(-36.8485, 174.7633), population: 1695200),
    ];
  }
} 