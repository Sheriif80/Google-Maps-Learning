import 'package:location/location.dart';

Future<void> checkIfLocationServiceIsEnabled(Location location) async {
  bool isServiceEnabled = await location.serviceEnabled();
  if (!isServiceEnabled) {
    isServiceEnabled = await location.requestService();
    if (!isServiceEnabled) {
      // TODO : Show error to user to enable location service
    }
  }
}
