import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';
import '../services/participation_service.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  final String title;
  const HomeScreen({super.key, required this.title});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final String fairName = "Southern University College Education & Job Fair 2026";
  final LatLng fairLocation = const LatLng(1.5336, 103.6819);
  final double fairRadius = 150.0;
  final int fairPoints = 100;

  LatLng? userLocation;
  String address = "Searching for GPS...";
  int totalPoints = 0;
  bool isAtFair = false;

  final MapController _mapController = MapController();
  final LocationService _locationService = LocationService();

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    try {
      Position pos = await _locationService.getCurrentLocation();
      String addr = await _locationService.getAddressFromCoordinates(pos.latitude, pos.longitude);
      int points = await ParticipationService.getTotalPoints();
      double distance = Geolocator.distanceBetween(
          pos.latitude, pos.longitude, fairLocation.latitude, fairLocation.longitude);

      setState(() {
        userLocation = LatLng(pos.latitude, pos.longitude);
        address = addr;
        totalPoints = points;
        isAtFair = distance <= fairRadius;
      });
      _mapController.move(userLocation!, 16.0);
    } catch (e) {
      setState(() => address = "GPS Signal Lost");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. Beautiful High-Contrast Map (Waze Style)
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(initialCenter: fairLocation, initialZoom: 15.0),
            children: [
              TileLayer(
                urlTemplate: "https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png",
              ),
              CircleLayer(circles: [
                CircleMarker(
                  point: fairLocation,
                  radius: fairRadius,
                  useRadiusInMeter: true,
                  color: const Color(0xFF33CCFF).withValues(alpha: 0.15),
                  borderColor: const Color(0xFF33CCFF),
                  borderStrokeWidth: 3,
                ),
              ]),
              MarkerLayer(markers: [
                if (userLocation != null)
                  Marker(
                    point: userLocation!,
                    child: const Icon(Icons.navigation, color: Color(0xFF007AFF), size: 30), // Waze Navigation Icon
                  ),
                Marker(
                  point: fairLocation,
                  width: 60,
                  height: 60,
                  child: Image.network('https://cdn-icons-png.flaticon.com/512/2991/2991231.png'), // Goal Icon
                ),
              ]),
            ],
          ),

          // 2. Floating Search Bar Style Status
          Positioned(
            top: 50, left: 20, right: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))],
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, color: Colors.grey),
                  const SizedBox(width: 10),
                  Expanded(child: Text(address, style: const TextStyle(fontSize: 14, color: Colors.black87), overflow: TextOverflow.ellipsis)),
                  CircleAvatar(backgroundColor: Colors.grey.shade200, child: const Icon(Icons.person, color: Colors.blue, size: 20)),
                ],
              ),
            ),
          ),

          // 3. Floating History Button
          Positioned(
            right: 20, bottom: 280,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.white,
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const HistoryScreen())),
              child: const Icon(Icons.history, color: Colors.black54),
            ),
          ),

          // 4. Waze-Style Bottom Navigation Card
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: Container(
              padding: const EdgeInsets.all(25),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(fairName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20)),
                            Text(isAtFair ? "You've arrived at your destination!" : "Heading to destination...", 
                                 style: TextStyle(color: isAtFair ? Colors.green : Colors.grey, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: const Color(0xFFF2F4F7), borderRadius: BorderRadius.circular(15)),
                        child: Column(
                          children: [
                            const Text("POINTS", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                            Text("$totalPoints", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF33CCFF))),
                          ],
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: isAtFair ? _joinFair : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF33CCFF),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        elevation: 0,
                      ),
                      child: const Text("GO / JOIN FAIR", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _joinFair() async {
    await ParticipationService.recordParticipation(fairName, fairPoints, address);
    await _refreshData();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: const Text("Destination Reached! Points Earned."), behavior: SnackBarBehavior.floating),
    );
  }
}