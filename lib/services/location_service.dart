import 'dart:async';
import 'package:flutter/services.dart';
import 'package:location/location.dart';

class LocationService {
  final Location location = Location();
  // This method's value that is returned can be a bool value to be
  // handled in the UI and return widget based on the value
  // but for now , just throw exception if location service is disabled
  Future<void> checkIfLocationServiceIsEnabled() async {
    try {
      bool isServiceEnabled = await location.serviceEnabled();
      if (!isServiceEnabled) {
        isServiceEnabled = await location.requestService();
        if (!isServiceEnabled) {
          throw Exception("Location service is disabled, please enable it");
        }
      }
    } on PlatformException catch (e) {
      if (e.code == 'SERVICE_STATUS_ERROR') {
        // The service is not yet bound (common in release mode on fast startup). Wait and retry.
        await Future.delayed(const Duration(milliseconds: 500));
        await checkIfLocationServiceIsEnabled();
      } else {
        rethrow;
      }
    }
  }

  Future<bool> checkAndRequestLocationPermission() async {
    PermissionStatus permissionStatus = await location
        .hasPermission(); // first check
    if (permissionStatus == PermissionStatus.deniedForever) {
      return false;
    }
    if (permissionStatus == PermissionStatus.denied) {
      permissionStatus = await location.requestPermission(); // request
      return permissionStatus == PermissionStatus.granted;
    }
    return true;
  }

  StreamSubscription<LocationData>? getRealTimeLocation(
    void Function(LocationData) onData,
  ) {
    location.changeSettings(distanceFilter: 2);
    return location.onLocationChanged.listen(onData);
  }
}
