// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 08 Lesson 10 - Part B: map centred on FCSIT with buttons and tooltips

import 'package:free_map/free_map.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'map_config.dart';

class HotelMapPage extends StatefulWidget {
  const HotelMapPage({
    super.key,
    this.mapController,
    this.tiles,
    this.mapKey = kMapTilerKey,
  });

  /// Tests pass their own controller to read the camera.
  final MapController? mapController;

  /// Tests pass a plain widget here, so no tiles are downloaded.
  final Widget? tiles;

  /// The MapTiler key. It comes from env.json, never from the code.
  final String mapKey;

  @override
  State<HotelMapPage> createState() => _HotelMapPageState();
}

class _HotelMapPageState extends State<HotelMapPage> {
  late final MapController _map = widget.mapController ?? MapController();

  @override
  void dispose() {
    if (widget.mapController == null) _map.dispose();
    super.dispose();
  }

  Widget _tileLayer() {
    return widget.tiles ??
        TileLayer(
          urlTemplate:
              'https://api.maptiler.com/maps/openstreetmap/{z}/{x}/{y}.jpg'
              '?key=${widget.mapKey}',
          userAgentPackageName: 'com.example.hotel_reservation_app',
        );
  }

  Widget _mapButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return IconButton.filled(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        backgroundColor: kCharcoal,
        foregroundColor: Colors.white,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Hotel Map', style: serifStyle(size: 22)),
        centerTitle: true,
        backgroundColor: kIvory,
        foregroundColor: kCharcoal,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: kFcsit,
              initialZoom: 15.0,
              minZoom: 10.0,
              maxZoom: 20.0,
            ),
            children: [
              _tileLayer(),
              MarkerLayer(
                rotate: true,
                markers: [
                  Marker(
                    point: kFcsit,
                    width: 44,
                    height: 44,
                    child: const Tooltip(
                      message: 'FCSIT, UNIMAS',
                      child: Icon(Icons.school, color: kGold, size: 36),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            top: 12,
            left: 12,
            child: Column(
              children: [
                _mapButton(
                  icon: Icons.home_work_outlined,
                  tooltip: 'Go to FCSIT',
                  onPressed: () => _map.move(kFcsit, 15.0),
                ),
                const SizedBox(height: 8),
                _mapButton(
                  icon: Icons.add,
                  tooltip: 'Zoom in',
                  onPressed: () =>
                      _map.move(_map.camera.center, _map.camera.zoom + 1.0),
                ),
                const SizedBox(height: 8),
                _mapButton(
                  icon: Icons.remove,
                  tooltip: 'Zoom out',
                  onPressed: () =>
                      _map.move(_map.camera.center, _map.camera.zoom - 1.0),
                ),
              ],
            ),
          ),
          if (widget.mapKey.isEmpty)
            const Positioned(
              left: 12,
              right: 12,
              bottom: 40,
              child: LuxCard(
                key: Key('map_key_missing'),
                padding: EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.key_off_outlined, color: kError),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Map key missing. Run the app with '
                        '--dart-define-from-file=env.json',
                        style: TextStyle(color: kBrown, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const Positioned(
            left: 8,
            bottom: 8,
            child: Text(
              '© MapTiler © OpenStreetMap contributors',
              style: TextStyle(fontSize: 10, color: kBrown),
            ),
          ),
        ],
      ),
    );
  }
}