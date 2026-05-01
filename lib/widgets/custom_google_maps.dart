import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_app/helpers/convert_marker.dart';
import 'package:google_maps_app/models/place_model.dart';
import 'package:google_maps_app/services/location_service.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';

class CustomGoogleMaps extends StatefulWidget {
  const CustomGoogleMaps({super.key});

  @override
  State<CustomGoogleMaps> createState() => _CustomGoogleMapsState();
}

class _CustomGoogleMapsState extends State<CustomGoogleMaps> {
  late CameraPosition initialCameraPosition;
  late CameraTargetBounds cameraTargetBounds;
  GoogleMapController? googleMapController;
  String? _mapStyle;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  final Set<Polygon> _polygons = {};
  final Set<Circle> _circles = {};

  // final Location location = Location();
  StreamSubscription<LocationData>? locationSubscription;

  late LocationService locationService;

  @override
  void initState() {
    super.initState();
    initialCameraPosition = const CameraPosition(
      target: LatLng(24.7136, 46.6753),
      zoom: 12,
    );
    locationService = LocationService();
    loadMapStyle();
    //  loadMarkers();
    loadPolylines();
    loadPolygons();
    loadCircles();
    updateLocation();

    // cameraTargetBounds = CameraTargetBounds(
    //   LatLngBounds(
    //     southwest: const LatLng(24.03722, 45.51944),
    //     northeast: const LatLng(25.1125, 46.9125),
    //   ),
    // );
  }

  Future<void> loadMapStyle() async {
    final String style = await rootBundle.loadString(
      'assets/map_styles/night_map_style.json',
    );
    setState(() {
      _mapStyle = style;
    });
  }

  void loadMarkers() async {
    // final Marker marker = const Marker(
    //   markerId: MarkerId("1"),
    //   position: LatLng(27.940325075705758, 30.82264086735967),
    //   infoWindow: InfoWindow(title: "Marker 1", snippet: "Marker 1"),
    // );
    // _markers.add(marker);
    final BitmapDescriptor markerIcon = await getBytesFromAsset(
      'assets/images/marker.png',
      20,
    );

    for (var place in places) {
      final Marker marker = Marker(
        icon: markerIcon,
        markerId: MarkerId(place.placeId),
        position: place.location,
        infoWindow: InfoWindow(title: place.name),
      );
      _markers.add(marker);
    }
  }

  void loadPolylines() {
    final Polyline polyline = const Polyline(
      polylineId: PolylineId("1"),
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
      color: Colors.red,
      width: 2,
      points: [
        LatLng(27.93838245000422, 30.830657671574097),
        LatLng(27.94020073694342, 30.820423155048243),
        LatLng(27.940353510424057, 30.82302710542269),
      ],
    );
    _polylines.add(polyline);
  }

  void loadPolygons() {
    final Polygon polygon = Polygon(
      fillColor: Colors.amber.withValues(alpha: 0.156),
      strokeColor: Colors.amber,
      strokeWidth: 2,
      polygonId: const PolygonId("1"),
      holes: const [
        [
          LatLng(27.92984087449142, 30.823771119258396),
          LatLng(27.928959308979994, 30.82409298431092),
          LatLng(27.929172702630176, 30.824441545804564),
        ],
      ],
      points: const [
        LatLng(27.92838245000422, 30.830657671574097),
        LatLng(27.92020073694342, 30.820423155048243),
        LatLng(27.930353510424057, 30.82302710542269),
        LatLng(27.93533940596456, 30.81958314954695),
      ],
    );
    _polygons.add(polygon);
  }

  void loadCircles() {
    final Circle circle = Circle(
      circleId: const CircleId('1'),
      center: const LatLng(27.93462097893597, 30.81639097609728),
      radius: 1000,
      fillColor: Colors.blue.withValues(alpha: 0.125),
      strokeColor: Colors.blue,
      strokeWidth: 2,
    );
    _circles.add(circle);
  }

  // void getLocationData() async {
  //   await location.changeSettings(
  //     distanceFilter: 2,
  //     //   accuracy: LocationAccuracy.balanced,
  //   );
  //   locationSubscription = location.onLocationChanged.listen((
  //     locationData,
  //   ) async {
  //     if (googleMapController != null) {
  //       final BitmapDescriptor markerIcon = await getBytesFromAsset(
  //         'assets/images/blue_dot.png',
  //         20,
  //       );
  //       final Marker marker = Marker(
  //         icon: markerIcon,
  //         markerId: const MarkerId("currentLocation"),
  //         position: LatLng(locationData.latitude!, locationData.longitude!),
  //       );

  //       setState(() {
  //         _markers.add(marker);
  //         log(_markers.last.position.toString());
  //       });
  //       final CameraPosition cameraPosition = CameraPosition(
  //         target: LatLng(locationData.latitude!, locationData.longitude!),
  //         zoom: 18,
  //       );
  //       googleMapController?.animateCamera(
  //         CameraUpdate.newCameraPosition(cameraPosition),
  //       );
  //     }
  //   });
  // }

  void updateLocation() async {
    try {
      await locationService.checkIfLocationServiceIsEnabled();
      final bool isGranted = await locationService
          .checkAndRequestLocationPermission();
      if (isGranted) {
        locationSubscription = locationService.getRealTimeLocation((
          locationData,
        ) async {
          if (googleMapController != null) {
            final BitmapDescriptor markerIcon = await getBytesFromAsset(
              'assets/images/blue_dot.png',
              20,
            );
            final Marker marker = Marker(
              icon: markerIcon,
              markerId: const MarkerId("currentLocation"),
              position: LatLng(locationData.latitude!, locationData.longitude!),
            );

            setState(() {
              _markers.add(marker);
              log(_markers.last.position.toString());
            });
            // final CameraPosition cameraPosition = CameraPosition(
            //   target: LatLng(locationData.latitude!, locationData.longitude!),
            //   zoom: 18,
            // );
            googleMapController?.animateCamera(
              CameraUpdate.newLatLng(
                LatLng(locationData.latitude!, locationData.longitude!),
              ),
            );
          }
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permission not granted')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
    googleMapController?.dispose();
    locationSubscription?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GoogleMap(
          // cameraTargetBounds: cameraTargetBounds,
          circles: _circles,
          polygons: _polygons,
          polylines: _polylines,
          markers: _markers,
          style: _mapStyle,
          onMapCreated: (controller) async {
            googleMapController = controller;
          },
          initialCameraPosition: initialCameraPosition,
        ),
        Positioned(
          bottom: 10,
          right: 50,
          left: 50,
          child: ElevatedButton(
            onPressed: () async {
              await googleMapController?.animateCamera(
                CameraUpdate.newLatLng(
                  const LatLng(27.940325075705758, 30.82264086735967),
                ),
              );
            },
            child: const Text("Change position"),
          ),
        ),
      ],
    );
  }
}
