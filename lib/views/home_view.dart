import 'package:flutter/material.dart';
import 'package:google_maps_app/widgets/custom_google_maps.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Google Maps"), centerTitle: true),
      body: const CustomGoogleMaps(),
    );
  }
}
