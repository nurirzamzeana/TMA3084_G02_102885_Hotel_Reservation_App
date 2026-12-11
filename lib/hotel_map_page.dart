// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 08 Lesson 10 - Part B: map centred on FCSIT with buttons, tooltips,
// hotel markers from Cloud Firestore, Locate me and the nearest hotel message

import 'package:free_map/free_map.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'hotel.dart';
import 'hotel_repository.dart';
import 'location_service.dart';
import 'map_config.dart';
import 'nearest_hotel.dart';

class HotelMapPage extends StatefulWidget {
  const HotelMapPage({
    super.key,
    this.mapController,
    this.tiles,
    this.mapKey = kMapTilerKey,
    this.hotelRepository,
    this.locationService,
  });

  /// Tests pass their own controller to read the camera.
  final MapController? mapController;

  /// Tests pass a plain widget here, so no tiles are downloaded.
  final Widget? tiles;

  /// The MapTiler key. It comes from env.json, never from the code.
  final String mapKey;

  /// Where the hotels come from. When null, no hotel markers are shown.
  final HotelRepository? hotelRepository;

  /// Tests pass a fake here. The app uses the phone's GPS when it is null.
  final LocationService? locationService;

  @override
  State<HotelMapPage> createState() => _HotelMapPageState();
}

class _HotelMapPageState extends State<HotelMapPage> {
  late final MapController _map = widget.mapController ?? MapController();
  late final Stream<List<Hotel>>? _hotels =
      widget.hotelRepository?.watchHotels();
  late final LocationService _location =
      widget.locationService ?? GeolocatorLocationService();

  List<Hotel> _latestHotels = const [];
  bool _locating = false;
  LatLng? _userPosition;
  ({String text, bool isError})? _note;

  @override
  void dispose() {
    if (widget.mapController == null) _map.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    if (_locating) return;
    setState(() {
      _locating = true;
      _note = null;
    });
    try {
      final here = await _location.currentLocation();
      if (!mounted) return;
      final nearest =
          findNearestHotel(_latestHotels, here.latitude, here.longitude);
      final position = LatLng(here.latitude, here.longitude);
      setState(() {
        _locating = false;
        _userPosition = position;
        _note = nearest == null
            ? (text: 'No hotels to compare yet.', isError: false)
            : (
                text: 'Nearest hotel: ${nearest.hotel.name}, '
                    '${formatDistance(nearest.metres)} away',
                isError: false,
              );
      });
      _map.move(position, 14.0);
    } on LocationException catch (e) {
      if (!mounted) return;
      setState(() {
        _locating = false;
        _note = (text: e.message, isError: true);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _locating = false;
        _note = (
          text: 'Could not get your location. Please try again.',
          isError: true,
        );
      });
    }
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
    required VoidCallback? onPressed,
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

  Marker _hotelMarker(Hotel hotel) {
    return Marker(
      point: hotel.position,
      width: 44,
      height: 44,
      child: Tooltip(
        message: hotel.label,
        triggerMode: TooltipTriggerMode.tap,
        child: const Icon(Icons.hotel, color: kCharcoal, size: 34),
      ),
    );
  }

  // The small chip at the top right: loading, error or the hotel count.
  ({String text, bool isError})? _status(AsyncSnapshot<List<Hotel>> snapshot) {
    if (widget.hotelRepository == null) return null;
    if (snapshot.hasError) {
      final error = snapshot.error;
      return (
        text: error is HotelException
            ? error.message
            : 'Could not load the hotels.',
        isError: true,
      );
    }
    if (!snapshot.hasData) return (text: 'Loading hotels...', isError: false);
    final count = snapshot.data!.length;
    return (text: count == 1 ? '1 hotel' : '$count hotels', isError: false);
  }

  Widget _noteCard(({String text, bool isError}) note) {
    final tone = note.isError ? kError : kBrown;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: LuxCard(
        key: const Key('location_note'),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(
              note.isError ? Icons.location_off_outlined : Icons.hotel,
              color: note.isError ? kError : kGold,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                note.text,
                style: TextStyle(color: tone, fontSize: 13),
              ),
            ),
          ],
        ),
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
      body: StreamBuilder<List<Hotel>>(
        stream: _hotels,
        builder: (context, snapshot) {
          final hotels = snapshot.data ?? const <Hotel>[];
          _latestHotels = hotels;
          final status = _status(snapshot);
          final user = _userPosition;
          final note = _note;
          return Stack(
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
                      ...hotels.map(_hotelMarker),
                      if (user != null)
                        Marker(
                          point: user,
                          width: 44,
                          height: 44,
                          child: const Tooltip(
                            message: 'You are here',
                            child: Icon(
                              Icons.person_pin_circle,
                              color: Colors.blue,
                              size: 38,
                            ),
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
                      icon: Icons.my_location,
                      tooltip: 'Locate me',
                      onPressed: _locating ? null : _locate,
                    ),
                    const SizedBox(height: 8),
                    _mapButton(
                      icon: Icons.add,
                      tooltip: 'Zoom in',
                      onPressed: () => _map.move(
                        _map.camera.center,
                        _map.camera.zoom + 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _mapButton(
                      icon: Icons.remove,
                      tooltip: 'Zoom out',
                      onPressed: () => _map.move(
                        _map.camera.center,
                        _map.camera.zoom - 1.0,
                      ),
                    ),
                  ],
                ),
              ),
              if (status != null)
                Positioned(
                  top: 12,
                  right: 12,
                  left: 72,
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Container(
                      key: const Key('hotel_status'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: kBorder),
                      ),
                      child: Text(
                        status.text,
                        style: TextStyle(
                          color: status.isError ? kError : kBrown,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 28,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (note != null) _noteCard(note),
                    if (widget.mapKey.isEmpty)
                      const LuxCard(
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
                  ],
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
          );
        },
      ),
    );
  }
}