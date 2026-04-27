import 'package:google_maps_flutter/google_maps_flutter.dart';

class PlaceModel {
  final String placeId;
  final String name;
  final LatLng location;

  PlaceModel({
    required this.placeId,
    required this.name,
    required this.location,
  });
}

List<PlaceModel> places = [
  PlaceModel(
    placeId: "1",
    name: "بسكر",
    location: const LatLng(27.93838245000422, 30.820657671574097),
  ),
  PlaceModel(
    placeId: "2",
    name: "مسجد الصحابة",
    location: const LatLng(27.94020073694342, 30.820423155048243),
  ),
  PlaceModel(
    placeId: "3",
    name: "مسجد التقوى",
    location: const LatLng(27.940353510424057, 30.82302710542269),
  ),
];
