import 'package:location/location.dart';

Future<bool> checkAndRequestLocationPermission(Location location) async {
  PermissionStatus permissionStatus = await location
      .hasPermission(); // first check
  if (permissionStatus == PermissionStatus.deniedForever) {
    return false;
  }
  if (permissionStatus == PermissionStatus.denied) {
    permissionStatus = await location.requestPermission(); // request
    if (permissionStatus != PermissionStatus.granted) {
      return false;
      // TODO: Show error to user to enable location permission
    }
  }
  return true;
}
