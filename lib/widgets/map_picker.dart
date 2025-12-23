import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapPicker extends StatefulWidget {
  final LatLng initialPosition;
  const MapPicker({super.key, required this.initialPosition});

  @override
  State<MapPicker> createState() => _MapPickerState();
}

class _MapPickerState extends State<MapPicker> {
  LatLng? selectedPosition;

  @override
  void initState() {
    super.initState();
    selectedPosition = widget.initialPosition;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Selecione o local no mapa')),
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: selectedPosition!,
          zoom: 15,
        ),
        onTap: (pos) {
          setState(() {
            selectedPosition = pos;
          });
        },
        markers: selectedPosition != null
            ? {
                Marker(
                  markerId: const MarkerId('selected'),
                  position: selectedPosition!,
                ),
              }
            : {},
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pop(context, selectedPosition);
        },
        child: const Icon(Icons.check),
        tooltip: 'Confirmar local',
      ),
    );
  }
}