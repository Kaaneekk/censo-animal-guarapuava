import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

/// Mapinha (OpenStreetMap) com um marcador no ponto informado.
class MapaPonto extends StatelessWidget {
  const MapaPonto({
    super.key,
    required this.latitude,
    required this.longitude,
    this.altura = 220,
  });

  final double latitude;
  final double longitude;
  final double altura;

  @override
  Widget build(BuildContext context) {
    final ponto = LatLng(latitude, longitude);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: altura,
        child: FlutterMap(
          options: MapOptions(initialCenter: ponto, initialZoom: 16),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'br.com.camporeal.censo_animal',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: ponto,
                  width: 40,
                  height: 40,
                  alignment: Alignment.topCenter,
                  child: Icon(
                    Icons.location_on,
                    size: 40,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ),
            // Crédito obrigatório do OpenStreetMap (texto simples no canto).
            Align(
              alignment: Alignment.bottomRight,
              child: Container(
                color: Colors.white70,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                child: const Text(
                  '© OpenStreetMap',
                  style: TextStyle(fontSize: 10, color: Colors.black87),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
