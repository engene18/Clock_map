import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/alarm_model.dart';
import '../services/storage_service.dart';
import '../services/location_service.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  final StorageService _storage = StorageService();
  LatLng? _selectedPosition;
  GoogleMapController? _mapController;
  double _radius = 200;
  final TextEditingController _nameController = TextEditingController();
  final Set<Marker> _markers = {};
  final Set<Circle> _circles = {};
  bool _isLoading = true;

  static const List<String> quickNames = ['Bus stop', 'University', 'Office'];

  @override
  void initState() {
    super.initState();
    _initMap();
  }

  Future<void> _initMap() async {
    final pos = await LocationService.getCurrentPosition();
    if (pos != null) {
      setState(() {
        _selectedPosition = LatLng(pos.latitude, pos.longitude);
        _isLoading = false;
      });
      _updateCircle();
      _addMarker();
    } else {
      setState(() {
        _selectedPosition = const LatLng(55.751244, 37.618423);
        _isLoading = false;
      });
      _updateCircle();
      _addMarker();
    }
  }

  void _addMarker() {
    if (_selectedPosition == null) return;
    _markers.clear();
    _markers.add(
      Marker(
        markerId: const MarkerId('selected'),
        position: _selectedPosition!,
        draggable: true,
        onDragEnd: (newPos) {
          setState(() {
            _selectedPosition = newPos;
            _updateCircle();
            _addMarker();
          });
        },
      ),
    );
  }

  void _updateCircle() {
    if (_selectedPosition == null) {
      _circles.clear();
      return;
    }
    _circles.clear();
    _circles.add(
      Circle(
        circleId: const CircleId('geofence_circle'),
        center: _selectedPosition!,
        radius: _radius,
        fillColor: Colors.blue.withOpacity(0.3),
        strokeColor: Colors.blue,
        strokeWidth: 2,
      ),
    );
  }

  void _onMapTap(LatLng position) {
    setState(() {
      _selectedPosition = position;
      _updateCircle();
      _addMarker();
    });
  }

  void _onRadiusChanged(double newRadius) {
    setState(() {
      _radius = newRadius;
      _updateCircle();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Set Destination')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Карта – занимает 60% высоты
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.55,
            child: GoogleMap(
              onMapCreated: (ctrl) => _mapController = ctrl,
              initialCameraPosition: CameraPosition(
                target: _selectedPosition!,
                zoom: 14,
              ),
              onTap: _onMapTap,
              markers: _markers,
              circles: _circles,
            ),
          ),
          // Форма ввода – остальная часть экрана, с прокруткой
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Destination name',
                      hintText: 'e.g., Bus stop, University, Office',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: quickNames.map((n) => ActionChip(
                      label: Text(n),
                      onPressed: () => _nameController.text = n,
                    )).toList(),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Text('Radius: ${_radius.toInt()} m'),
                      Expanded(
                        child: Slider(
                          min: 100,
                          max: 500,
                          divisions: 8,
                          value: _radius,
                          onChanged: _onRadiusChanged,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Кнопка сохранения – всегда видна
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: (_selectedPosition == null || _nameController.text.trim().isEmpty)
                          ? null
                          : () async {
                        final newAlarm = AlarmModel(
                          id: const Uuid().v4(),
                          name: _nameController.text.trim(),
                          latitude: _selectedPosition!.latitude,
                          longitude: _selectedPosition!.longitude,
                          radius: _radius.toInt(),
                          isActive: true,
                        );
                        await _storage.addAlarm(newAlarm);
                        if (mounted) Navigator.pop(context, true);
                      },
                      icon: const Icon(Icons.save),
                      label: const Text('Save Alarm'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}