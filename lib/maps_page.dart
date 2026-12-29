import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'app_colors.dart';
import 'komponen.dart';
import 'kontak.dart';

// Koordinat toko Warung Kevin (Bandungrejo, Mranggen, Demak)
const double kLat = -7.023075;
const double kLng = 110.505710;

// Halaman lokasi warung dengan peta OpenStreetMap
class MapsPage extends StatelessWidget {
  const MapsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lokasi / Maps')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 300,
                  child: FlutterMap(
                    options: const MapOptions(
                      initialCenter: LatLng(kLat, kLng),
                      initialZoom: 16,
                    ),
                    children: [
                      // Gambar peta gratis dari OpenStreetMap tanpa API key
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.warung_kevin',
                      ),
                      const MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(kLat, kLng),
                            width: 48,
                            height: 48,
                            child: Icon(Icons.location_on, color: AppColors.utama, size: 48),
                          ),
                        ],
                      ),
                      const SimpleAttributionWidget(
                        source: Text('OpenStreetMap', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const KartuPutih(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    JudulBagian('Warung Kevin'),
                    Text('Bandungrejo, Mranggen, Demak'),
                  ],
                ),
              ),
              TombolUtama(
                teks: 'Buka di Google Maps',
                ikon: Icons.map,
                onTekan: () => bukaAtauBeriTahu(
                  context,
                  Uri.parse('https://www.google.com/maps/search/?api=1&query=$kLat,$kLng'),
                  'Google Maps',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
