import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

Future<BitmapDescriptor> getBytesFromAsset(String path, int width) async {
  // 1. Get the raw bytes from your assets folder
  final ByteData data = await rootBundle.load(path);

  // 2. Convert to a codec
  final ui.Codec codec = await ui.instantiateImageCodec(
    data.buffer.asUint8List(),
    targetWidth: width, // This handles the resizing perfectly
  );

  // 3. Get the specific frame (for static images, it's just frame 0)
  final ui.FrameInfo fi = await codec.getNextFrame();

  // 4. Convert it to the final byte format Google Maps needs
  final bytes = (await fi.image.toByteData(
    format: ui.ImageByteFormat.png,
  ))!.buffer.asUint8List();

  return BitmapDescriptor.bytes(bytes);
}
