// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:geolocator/geolocator.dart';
//
// void main() {
//   runApp(const MaterialApp(home: GeofenceApp()));
// }
//
// class GeofenceApp extends StatefulWidget {
//   const GeofenceApp({super.key});
//
//   @override
//   State<GeofenceApp> createState() => _GeofenceAppState();
// }
//
// class _GeofenceAppState extends State<GeofenceApp> {
//   // ------------------------------------------
//   // 1. SETTINGS: Set your target location here
//   // ------------------------------------------
//   // Example: Googleplex. Change this to your current location to test!
//   final double targetLat = 18.48997177947855 ;
//   final double targetLng = 73.81273661949436;
//   final double radius = 200.0; // 50 Meters
//
//   String _status = "Click Button to Start";
//   String _distance = "0";
//   Color _color = Colors.grey;
//   StreamSubscription<Position>? _positionStream;
//
//   // ------------------------------------------
//   // 2. THE GEOFENCING LOGIC
//   // ------------------------------------------
//   Future<void> _startGeofencing() async {
//
//     // A. Check Permissions
//     LocationPermission permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//       if (permission == LocationPermission.denied) {
//         setState(() => _status = "Permission Denied");
//         return;
//       }
//     }
//
//     setState(() => _status = "Scanning Location...");
//
//     // B. Start Listening to movement
//     const LocationSettings locationSettings = LocationSettings(
//       accuracy: LocationAccuracy.high,
//       distanceFilter: 0,
//     );
//
//     _positionStream = Geolocator.getPositionStream(locationSettings: locationSettings)
//         .listen((Position position) {
//
//       // C. Calculate Distance (The Math)
//       double distanceInMeters = Geolocator.distanceBetween(
//         targetLat,
//         targetLng,
//         position.latitude,
//         position.longitude,
//       );
//
//       // D. Check if Inside or Outside
//       if (distanceInMeters <= radius) {
//         setState(() {
//           _status = "INSIDE GEOFENCE";
//           _color = Colors.green;
//           _distance = distanceInMeters.toStringAsFixed(1);
//         });
//       } else {
//         setState(() {
//           _status = "OUTSIDE GEOFENCE";
//           _color = Colors.red;
//           _distance = distanceInMeters.toStringAsFixed(1);
//         });
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _positionStream?.cancel();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Geofencing Demo")),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(20),
//               color: _color.withOpacity(0.2),
//               child: Column(
//                 children: [
//                   Text(_status, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _color)),
//                   const SizedBox(height: 10),
//                   Text("Distance to target: $_distance meters"),
//                   Text("Radius limit: $radius meters"),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 40),
//             ElevatedButton(
//               onPressed: _startGeofencing,
//               child: const Text("Start Geofencing Check"),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }


import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MaterialApp(home: NativeGeofence()));
}

class NativeGeofence extends StatefulWidget {
  const NativeGeofence({super.key});

  @override
  State<NativeGeofence> createState() => _NativeGeofenceState();
}

class _NativeGeofenceState extends State<NativeGeofence> {
  // 1. CHANNEL: This talks to the Native Kotlin code
  static const platform = MethodChannel('com.example.geofence/location');

  // 2. CONFIGURATION (Target Location)
  final double targetLat = 18.489950494749735;
  final double targetLng = 73.81277650937503;
  final double radius = 200.0;

  String _status = "Stopped";
  String _distanceDisplay = "0";
  Color _color = Colors.grey;
  Timer? _timer;

  // 3. START POLLING
  // Since we don't have a stream, we ask Android for location every 2 seconds
  void _startGeofencing() {
    setState(() => _status = "Starting...");

    _timer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      await _checkLocation();
    });
  }

  Future<void> _checkLocation() async {
    try {
      // Ask Native Android for "lat,long" string
      final String result = await platform.invokeMethod('getLocation');

      List<String> parts = result.split(',');
      double currentLat = double.parse(parts[0]);
      double currentLng = double.parse(parts[1]);

      // Calculate Distance manually
      double dist = _calculateDistance(targetLat, targetLng, currentLat, currentLng);

      // Check Geofence
      bool isInside = dist <= radius;

      setState(() {
        _distanceDisplay = dist.toStringAsFixed(1);
        if (isInside) {
          _status = "INSIDE";
          _color = Colors.green;
        } else {
          _status = "OUTSIDE";
          _color = Colors.red;
        }
      });

    } on PlatformException catch (e) {
      setState(() => _status = "Error: '${e.message}'.");
    }
  }

  // 4. THE MATH (Haversine Formula)
  // This calculates distance between two points on Earth without a package
  double _calculateDistance(lat1, lon1, lat2, lon2) {
    var p = 0.017453292519943295; // Pi / 180
    var c = cos;
    var a = 0.5 - c((lat2 - lat1) * p)/2 +
        c(lat1 * p) * c(lat2 * p) *
            (1 - c((lon2 - lon1) * p))/2;
    return 12742 * asin(sqrt(a)) * 1000; // 2 * R * 1000 (Result in Meters)
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("No Package Geofence")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(30),
              color: _color.withOpacity(0.3),
              child: Column(
                children: [
                  Text(_status, style: TextStyle(fontSize: 30, color: _color, fontWeight: FontWeight.bold)),
                  Text("Distance: $_distanceDisplay m"),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _startGeofencing,
              child: const Text("Start Tracking"),
            )
          ],
        ),
      ),
    );
  }
}