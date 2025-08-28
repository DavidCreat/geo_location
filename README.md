# 🌍 Explora Cercano - Mapa Interactivo de Norte de Santander

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev/)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)

Aplicación Flutter que muestra un mapa interactivo de Norte de Santander con puntos de interés y funcionalidades de geolocalización. Desarrollada por David Alexander Fonseca Pérez.

## 🚀 Características Principales

- Mapa interactivo con la región de Norte de Santander
- Visualización de municipios con polígonos semi-transparentes
- Puntos de interés categorizados (Parques, Cultura, Gastronomía, etc.)
- Filtrado de puntos de interés por categoría
- Geolocalización del usuario
- Interfaz de usuario intuitiva y responsiva
- Panel deslizable con detalles de ubicaciones

## 📱 Capturas de Pantalla

| Vista del Mapa | Filtros de Categoría | Detalles del Lugar |
|----------------|----------------------|-------------------|
| ![Vista del Mapa](imagenes/1.png) | ![Filtros](imagenes/2.png) | ![Detalles](imagenes/3.png) |

## 🛠️ Requisitos Previos

- Flutter SDK (última versión estable)
- Dart SDK (incluido con Flutter)
- Android Studio / Xcode (para emuladores)
- Dispositivo físico o emulador con GPS habilitado

## 📦 Instalación

1. Clona el repositorio:
   ```bash
   git clone https://github.com/DavidCreat/geo_location.git
   cd geo_location
   ```

2. Obtén las dependencias del proyecto:
   ```bash
   flutter pub get
   ```

3. Ejecuta la aplicación:
   ```bash
   flutter run
   ```

## 🎯 Casos de Uso

1. **Exploración de la Región**
   - Los usuarios pueden navegar por el mapa de Norte de Santander
   - Visualización de límites municipales con colores suaves
   - Zoom y desplazamiento táctil para una mejor exploración

2. **Búsqueda de Puntos de Interés**
   - Filtrado de lugares por categorías (Parques, Cultura, etc.)
   - Marcadores interactivos con iconos intuitivos
   - Panel de detalles con información relevante

3. **Navegación**
   - Botón para centrar el mapa en la ubicación actual
   - Visualización de la posición del usuario en tiempo real
   - Botón para centrar la vista en toda la región

## 🏗️ Estructura del Proyecto

```
lib/
├── main.dart          # Punto de entrada de la aplicación
├── models/           # Modelos de datos
├── screens/          # Pantallas principales
├── widgets/          # Componentes reutilizables
└── utils/            # Utilidades y constantes
```

## 🚀 Tecnologías Utilizadas

- **Flutter**: Framework de UI de Google
- **flutter_map**: Para la visualización de mapas
- **geolocator**: Para la geolocalización del dispositivo
- **latlong2**: Para el manejo de coordenadas geográficas

## 📝 Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo [LICENSE](LICENSE) para más detalles.

## ✨ Desarrollado por

**David Alexander Fonseca Pérez**
- GitHub: [@DavidCreat](https://github.com/DavidCreat)
- LinkedIn: [David Fonseca](https://www.linkedin.com/in/david-fonseca-perez/)

## 🤝 Contribuciones

¡Las contribuciones son bienvenidas! Siéntete libre de abrir un issue o enviar un pull request.

## 📄 Documentación Adicional

- [Documentación de Flutter](https://flutter.dev/docs)
- [Paquete flutter_map](https://pub.dev/packages/flutter_map)
- [Paquete geolocator](https://pub.dev/packages/geolocator)
