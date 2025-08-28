import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter/services.dart';

// Datos para las zonas de Norte de Santander
class Municipio {
  final String nombre;
  final List<LatLng> coordenadas;
  final Color color;
  final String descripcion;

  Municipio({
    required this.nombre,
    required this.coordenadas,
    required this.color,
    this.descripcion = '',
  });
}

// Puntos de interés
class PuntoInteres {
  final String id;
  final String nombre;
  final String tipo;
  final String descripcion;
  final String imagenUrl;
  final LatLng ubicacion;
  final String municipio;
  final IconData icono;

  PuntoInteres({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.descripcion,
    required this.imagenUrl,
    required this.ubicacion,
    required this.municipio,
    required this.icono,
  });
}

final List<Municipio> municipiosNorteDeSantander = [
  Municipio(
    nombre: 'Cúcuta',
    color: Colors.blue.withOpacity(0.15), // Más sutil
    coordenadas: [
      LatLng(7.8939, -72.5078),
      LatLng(7.8939, -72.4078),
      LatLng(7.7939, -72.4078),
      LatLng(7.7939, -72.5078),
    ],
    descripcion: 'Capital de Norte de Santander',
  ),
  // Otros municipios con opacidad reducida
  Municipio(
    nombre: 'Pamplona',
    color: Colors.green.withOpacity(0.12),
    coordenadas: [
      LatLng(7.3764, -72.6476),
      LatLng(7.3764, -72.5476),
      LatLng(7.2764, -72.5476),
      LatLng(7.2764, -72.6476),
    ],
  ),
  // ... (otros municipios con opacidad reducida)
];

// Lista de puntos de interés
final List<PuntoInteres> puntosDeInteres = [
  // Cúcuta
  PuntoInteres(
    id: '1',
    nombre: 'Parque Santander',
    tipo: 'Parque',
    descripcion: 'Principal parque de Cúcuta con gran valor histórico.',
    imagenUrl: 'https://example.com/parque_santander.jpg',
    ubicacion: LatLng(7.8939, -72.5078),
    municipio: 'Cúcuta',
    icono: Icons.park,
  ),
  PuntoInteres(
    id: '2',
    nombre: 'Casa de la Cultura',
    tipo: 'Cultura',
    descripcion: 'Centro cultural con exposiciones y eventos.',
    imagenUrl: 'https://example.com/casa_cultura.jpg',
    ubicacion: LatLng(7.8839, -72.4978),
    municipio: 'Cúcuta',
    icono: Icons.museum,
  ),
  // Agrega más puntos de interés...
];

// Tipos de puntos de interés para el filtro
final List<String> tiposPuntosInteres = [
  'Todos',
  'Parque',
  'Cultura',
  'Gastronomía',
  'Naturaleza',
  'Histórico',
];

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Set system UI overlay style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Explora Cercano',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Colors.blue,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: IconThemeData(color: Colors.blue),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
      ),
      home: const MapScreen(),
    );
  }
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class Place {
  final String id;
  final String name;
  final String type;
  final String description;
  final String imageUrl;
  final LatLng location;

  Place({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.imageUrl,
    required this.location,
  });
}

class _MapScreenState extends State<MapScreen> with SingleTickerProviderStateMixin {
  final MapController _mapController = MapController();
  LatLng? _currentPosition;
  bool _isLoading = true;
  List<PuntoInteres> _puntosFiltrados = [];
  PuntoInteres? _puntoSeleccionado;
  Place? _selectedPlace;  // Added missing _selectedPlace variable
  bool _showPlaceDetails = false;
  String _filtroActual = 'Todos';
  bool _menuDesplegado = false;
  late AnimationController _menuController;
  late Animation<double> _menuAnimation;
  List<Place> _places = [];

  @override
  void initState() {
    super.initState();
    _menuController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _menuAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _menuController, curve: Curves.easeInOut),
    );
    _getCurrentLocation();
    _filtrarPuntos('Todos');
  }

  @override
  void dispose() {
    _menuController.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    setState(() {
      _menuDesplegado = !_menuDesplegado;
      if (_menuDesplegado) {
        _menuController.forward();
      } else {
        _menuController.reverse();
      }
    });
  }

  void _filtrarPuntos(String tipo) {
    setState(() {
      _filtroActual = tipo;
      if (tipo == 'Todos') {
        _puntosFiltrados = List.from(puntosDeInteres);
      } else {
        _puntosFiltrados = puntosDeInteres
            .where((punto) => punto.tipo == tipo)
            .toList();
      }
    });
  }

  void _loadSamplePlaces() {
    // Sample places data - in a real app, this would come from an API
    _places = [
      Place(
        id: '1',
        name: 'Parque Santander',
        type: 'Parque',
        description: 'Principal parque de Cúcuta con gran valor histórico.',
        imageUrl: 'https://images.unsplash.com/photo-1501785888041-af3ef285b470?w=500',
        location: const LatLng(7.8939, -72.5078),
      ),
      Place(
        id: '2',
        name: 'Cafetería El Rincón',
        type: 'Restaurante',
        description: 'Café de especialidad y comida casera en un ambiente acogedor.',
        imageUrl: 'https://images.unsplash.com/photo-1445116572660-236099ec97a0?w=500',
        location: const LatLng(19.4316, -99.1342),
      ),
      Place(
        id: '3',
        name: 'Museo de Arte',
        type: 'Cultura',
        description: 'Exhibiciones de arte moderno y contemporáneo.',
        imageUrl: 'https://images.unsplash.com/photo-1531913764164-f85c52d6e654?w=500',
        location: const LatLng(19.4336, -99.1322),
      ),
    ];
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _isLoading = false;
          _currentPosition = LatLng(19.4326, -99.1332); // Ubicación por defecto (Ciudad de México)
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _isLoading = false;
            _currentPosition = LatLng(19.4326, -99.1332); // Ubicación por defecto
          });
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );

      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _currentPosition = LatLng(19.4326, -99.1332); // Ubicación por defecto en caso de error
      });
    }
  }

  Widget _buildMap() {
    if (_currentPosition == null) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
        ),
      );
    }
    
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _currentPosition!,
            initialZoom: 15.0,
            onTap: (_, __) => setState(() {
              _showPlaceDetails = false;
              _selectedPlace = null;
              _puntoSeleccionado = null;
            }),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.geo_localizacion',
            ),
            // Capa de polígonos para los municipios (más sutiles)
            PolygonLayer(
              polygons: [
                for (var municipio in municipiosNorteDeSantander)
                  Polygon(
                    points: municipio.coordenadas,
                    color: municipio.color,
                    borderColor: municipio.color.withOpacity(0.3),
                    borderStrokeWidth: 1.0,
                    isFilled: true,
                  ),
              ],
            ),
            // Capa de marcadores de puntos de interés
            MarkerLayer(
              markers: _puntosFiltrados.map((punto) => Marker(
                width: 40.0,
                height: 40.0,
                point: punto.ubicacion,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _puntoSeleccionado = punto;
                      _showPlaceDetails = true;
                    });
                    _mapController.move(punto.ubicacion, 15.0);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Icon(
                      punto.icono,
                      color: Colors.blue,
                      size: 24,
                    ),
                  ),
                ),
              )).toList(),
            ),
            // Current location marker
            MarkerLayer(
              markers: [
                Marker(
                  width: 50.0,
                  height: 50.0,
                  point: _currentPosition!,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.blue,
                      size: 40.0,
                    ),
                  ),
                ),
                // Nearby places markers
                ..._places.map((place) => Marker(
                  width: 40.0,
                  height: 40.0,
                  point: place.location,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedPlace = place;
                        _showPlaceDetails = true;
                      });
                      _mapController.move(place.location, 16.0);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        _getPlaceIcon(place.type),
                        color: Colors.blue,
                        size: 24,
                      ),
                    ),
                  ),
                )).toList(),
              ],
            ),
          ],
        ),
        
        // Botón de filtro desplegable
        Positioned(
          top: 100,
          right: 20,
          child: Column(
            children: [
              // Botón de filtro
              FloatingActionButton(
                heroTag: 'filtro',
                onPressed: _toggleMenu,
                backgroundColor: Colors.white,
                child: Icon(
                  _menuDesplegado ? Icons.close : Icons.filter_list,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 10),
              // Menú desplegable de filtros
              SizeTransition(
                sizeFactor: _menuAnimation,
                axis: Axis.vertical,
                child: Container(
                  width: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(12.0),
                        child: Text(
                          'Filtrar por tipo',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ),
                      ...tiposPuntosInteres.map((tipo) => ListTile(
                        title: Text(tipo),
                        leading: Icon(
                          _getIconForTipo(tipo),
                          color: _filtroActual == tipo ? Colors.blue : Colors.grey,
                        ),
                        onTap: () {
                          _filtrarPuntos(tipo);
                          _toggleMenu();
                        },
                        selected: _filtroActual == tipo,
                        selectedTileColor: Colors.blue.withOpacity(0.1),
                      )).toList(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Botones de control del mapa
        Positioned(
          bottom: 20,
          right: 20,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Botón para centrar en Norte de Santander
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                child: FloatingActionButton(
                  heroTag: 'norte_santander',
                  onPressed: _centrarEnNorteDeSantander,
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.map, color: Colors.blue),
                ),
              ),
              // Botón para ubicación actual
              FloatingActionButton(
                heroTag: 'mi_ubicacion',
                onPressed: _animateToCurrentLocation,
                backgroundColor: Colors.white,
                child: const Icon(Icons.my_location, color: Colors.blue),
              ),
            ],
          ),
        ),
        
        // Place details bottom sheet
        if (_showPlaceDetails)
          _selectedPlace != null
              ? _buildPlaceDetails(_selectedPlace!)
              : _puntoSeleccionado != null
                  ? _buildPlaceDetails(_puntoSeleccionado!)
                  : const SizedBox.shrink(),
      ],
    );
  }
  
  IconData _getPlaceIcon(String type) {
    switch (type.toLowerCase()) {
      case 'restaurante':
        return Icons.restaurant;
      case 'parque':
        return Icons.park;
      case 'cultura':
        return Icons.museum;
      default:
        return Icons.place;
    }
  }
  
  // Obtener icono según el tipo de punto de interés
  IconData _getIconForTipo(String tipo) {
    switch (tipo) {
      case 'Parque':
        return Icons.park;
      case 'Cultura':
        return Icons.museum;
      case 'Gastronomía':
        return Icons.restaurant;
      case 'Naturaleza':
        return Icons.nature;
      case 'Histórico':
        return Icons.landscape;
      default:
        return Icons.place;
    }
  }

  void _animateToCurrentLocation() async {
    if (_currentPosition != null) {
      _mapController.move(
        _currentPosition!,
        14.0, // Zoom más cercano para ver mejor los puntos de interés
      );
    }
  }
  
  // Método para centrar el mapa en Norte de Santander
  void _centrarEnNorteDeSantander() {
    _mapController.move(
      const LatLng(8.0922, -72.8814), // Coordenadas aproximadas del centro de Norte de Santander
      10.0, // Nivel de zoom para ver toda la región
    );
  }
  
  Widget _buildPlaceDetails(dynamic place) {
    // Handle both Place and PuntoInteres objects
    final bool isPuntoInteres = place is PuntoInteres;
    final String name = isPuntoInteres ? place.nombre : place.name;
    final String description = isPuntoInteres ? place.descripcion : place.description;
    final String type = isPuntoInteres ? place.tipo : place.type;
    final String imageUrl = isPuntoInteres ? place.imagenUrl : place.imageUrl;
    final IconData icon = isPuntoInteres ? place.icono : _getPlaceIcon(type);
    
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            
              // Place image
              Container(
                height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  image: NetworkImage(imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            
              const SizedBox(height: 12),
              
              // Place name and type
              Row(
                children: [
                  Icon(
                    icon,
                    color: Colors.blue,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    type.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.blue,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 4),
              
              Text(
                name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                description,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Action button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                onPressed: () {
                  // Action when button is pressed
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'VER MÁS INFORMACIÓN',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8), // Add some bottom padding
          ],
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explora Cercano'),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Search functionality
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          _isLoading
              ? const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                  ),
                )
              : _buildMap(),
              
          // App header gradient
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 100,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withOpacity(0.9),
                    Colors.white.withOpacity(0.7),
                    Colors.white.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
