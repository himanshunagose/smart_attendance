import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_attendance/core/utils/location_service.dart';
import 'package:smart_attendance/core/widgets/custom_button.dart';
import 'package:smart_attendance/core/widgets/gradient_app_bar.dart';
import 'package:smart_attendance/data/models/office_model.dart';
import 'package:smart_attendance/data/providers/office_provider.dart';

class ManageOfficeScreen extends StatefulWidget {
  final OfficeModel? office;

  const ManageOfficeScreen({super.key, this.office});

  @override
  State<ManageOfficeScreen> createState() => _ManageOfficeScreenState();
}

class _ManageOfficeScreenState extends State<ManageOfficeScreen> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _radiusController = TextEditingController(text: '100');

  LatLng _selectedLocation = const LatLng(0, 0);
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Set<Circle> _circles = {};

  @override
  void initState() {
    super.initState();
    if (widget.office != null) {
      _nameController.text = widget.office!.name;
      _addressController.text = widget.office!.address;
      _radiusController.text = widget.office!.radius.toString();
      _selectedLocation = LatLng(widget.office!.latitude, widget.office!.longitude);
      _updateMap();
    } else {
      _getCurrentLocation();
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      final pos = await LocationService.getCurrentLocation();
      if (pos != null) {
        setState(() {
          _selectedLocation = LatLng(pos.latitude, pos.longitude);
          _updateMap();
        });
        _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(_selectedLocation, 15),
        );
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  void _updateMap() {
    final double radius = double.tryParse(_radiusController.text) ?? 100;

    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId('office'),
          position: _selectedLocation,
          draggable: true,
          onDragEnd: (newPos) {
            setState(() {
              _selectedLocation = newPos;
              _updateMap();
              _fetchAddress();
            });
          },
        ),
      };

      _circles = {
        Circle(
          circleId: const CircleId('range'),
          center: _selectedLocation,
          radius: radius,
          fillColor: Colors.blue.withOpacity(0.2),
          strokeColor: Colors.blue,
          strokeWidth: 2,
        ),
      };
    });
  }

  Future<void> _fetchAddress() async {
    final address = await LocationService.getAddressFromLatLng(
      _selectedLocation.latitude,
      _selectedLocation.longitude,
    );
    setState(() {
      _addressController.text = address;
    });
  }

  Future<void> _save() async {
    if (_nameController.text.isEmpty || _addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    final provider = Provider.of<OfficeProvider>(context, listen: false);
    final office = OfficeModel(
      id: widget.office?.id ?? '',
      name: _nameController.text,
      address: _addressController.text,
      latitude: _selectedLocation.latitude,
      longitude: _selectedLocation.longitude,
      radius: double.parse(_radiusController.text),
    );

    if (widget.office != null) {
      await provider.updateOffice(office);
    } else {
      await provider.addOffice(office);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: widget.office != null ? 'Edit Office' : 'Add Office',
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: 300,
              child: Stack(
                children: [
                  GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _selectedLocation,
                      zoom: 15,
                    ),
                    onMapCreated: (controller) => _mapController = controller,
                    markers: _markers,
                    circles: _circles,
                    onTap: (pos) {
                      setState(() {
                        _selectedLocation = pos;
                        _updateMap();
                        _fetchAddress();
                      });
                    },
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)
                        ],
                      ),
                      child: Text(
                        'Tap on map or drag marker to select location',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Office Name',
                      prefixIcon: Icon(Icons.business),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      prefixIcon: Icon(Icons.location_on),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _radiusController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _updateMap(),
                    decoration: const InputDecoration(
                      labelText: 'Geofence Radius (meters)',
                      prefixIcon: Icon(Icons.radar),
                    ),
                  ),
                  const SizedBox(height: 32),
                  CustomButton(
                    text: widget.office != null ? 'Update Office' : 'Add Office',
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/*

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_attendance/core/utils/location_service.dart';
import 'package:smart_attendance/core/widgets/custom_button.dart';
import 'package:smart_attendance/core/widgets/gradient_app_bar.dart';
import 'package:smart_attendance/data/models/office_model.dart';
import 'package:smart_attendance/data/providers/office_provider.dart';
 import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:googlemaps_flutter_webservices/places.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';

class ManageOfficeScreen extends StatefulWidget {
  final OfficeModel? office;

  const ManageOfficeScreen({super.key, this.office});

  @override
  State<ManageOfficeScreen> createState() => _ManageOfficeScreenState();
}

*/
/*
class _ManageOfficeScreenState extends State<ManageOfficeScreen> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _radiusController = TextEditingController(text: '100');
  final TextEditingController _searchController = TextEditingController();

  LatLng _selectedLocation = const LatLng(0, 0);
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Set<Circle> _circles = {};

  // Google Maps Places
  late GoogleMapsPlaces _places;
  List<Prediction> _placeResults = [];
  bool _isLoading = false;
  bool _isAddressUpdating = false;
  MapType _currentMapType = MapType.normal;

  final String apiKey = "YOUR_API_KEY_HERE"; // Replace with your API key

  @override
  void initState() {
    super.initState();
    _places = GoogleMapsPlaces(apiKey: apiKey);

    if (widget.office != null) {
      _nameController.text = widget.office!.name;
      _addressController.text = widget.office!.address;
      _radiusController.text = widget.office!.radius.toString();
      _selectedLocation = LatLng(widget.office!.latitude, widget.office!.longitude);
      _searchController.text = widget.office!.address;
      _updateMap();
    } else {
      _getCurrentLocation();
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location services are disabled')),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permissions are denied')),
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permissions are permanently denied')),
        );
        return;
      }

      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        _selectedLocation = LatLng(position.latitude, position.longitude);
        _updateMap();
      });

      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_selectedLocation, 15),
      );

      await _updateAddressFromCoordinates();
    } catch (e) {
      debugPrint(e.toString());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error getting location: $e')),
      );
    }
  }

  // Search places with autocomplete
  Future<void> _searchPlaces(String query) async {
    if (query.isEmpty) {
      setState(() {
        _placeResults = [];
      });
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await _places.autocomplete(
        query,
        language: 'en',
        components: [Component(Component.country, "in")], // Change country as needed
      );

      if (response.status == "OK") {
        setState(() {
          _placeResults = response.predictions!;
        });
      }
    } catch (e) {
      debugPrint("Search error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Select place from autocomplete
  Future<void> _selectPlace(Prediction place) async {
    try {
      final detail = await _places.getDetailsByPlaceId(
        place.placeId!,
        language: 'en',
      );

      final loc = detail.result.geometry!.location;
      LatLng pos = LatLng(loc.lat, loc.lng);

      setState(() {
        _selectedLocation = pos;
        _searchController.text = place.description ?? "";
        _addressController.text = place.description ?? "";
        _placeResults = [];
        _updateMap();
      });

      _mapController?.animateCamera(CameraUpdate.newLatLng(pos));
    } catch (e) {
      debugPrint("Error selecting place: $e");
    }
  }

  // Update address from coordinates
  Future<void> _updateAddressFromCoordinates() async {
    if (_isAddressUpdating) return;

    _isAddressUpdating = true;

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        _selectedLocation.latitude,
        _selectedLocation.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark p = placemarks[0];
        String formattedAddress = _formatAddress(p);

        setState(() {
          _addressController.text = formattedAddress;
          _searchController.text = formattedAddress;
        });
      }
    } catch (e) {
      debugPrint("Reverse geocoding error: $e");
    }

    _isAddressUpdating = false;
  }

  // Format address from placemark
  String _formatAddress(Placemark p) {
    List<String> parts = [
      ?p.name,
      ?p.thoroughfare,
      ?p.subLocality,
      ?p.locality,
      ?p.administrativeArea,
      ?p.postalCode,
      ?p.country
    ];

    parts.removeWhere((e) => e == null || e.isEmpty);
    return parts.join(", ");
  }

  void _updateMap() {
    final double radius = double.tryParse(_radiusController.text) ?? 100;

    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId('office'),
          position: _selectedLocation,
          draggable: true,
          onDragEnd: (newPos) async {
            setState(() {
              _selectedLocation = newPos;
              _updateMap();
            });
            await _updateAddressFromCoordinates();
          },
        ),
      };

      _circles = {
        Circle(
          circleId: const CircleId('range'),
          center: _selectedLocation,
          radius: radius,
          fillColor: Colors.blue.withOpacity(0.2),
          strokeColor: Colors.blue,
          strokeWidth: 2,
        ),
      };
    });
  }

  void _toggleMapType() {
    setState(() {
      _currentMapType = _currentMapType == MapType.normal
          ? MapType.satellite
          : MapType.normal;
    });
  }

  Future<void> _save() async {
    if (_nameController.text.isEmpty || _addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    final provider = Provider.of<OfficeProvider>(context, listen: false);
    final office = OfficeModel(
      id: widget.office?.id ?? '',
      name: _nameController.text,
      address: _addressController.text,
      latitude: _selectedLocation.latitude,
      longitude: _selectedLocation.longitude,
      radius: double.parse(_radiusController.text),
    );

    if (widget.office != null) {
      await provider.updateOffice(office);
    } else {
      await provider.addOffice(office);
    }

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: widget.office != null ? 'Edit Office' : 'Add Office',
        actions: [
          IconButton(
            icon: const Icon(Icons.satellite_alt),
            onPressed: _toggleMapType,
          ),
        ],
      ),
      body:SingleChildScrollView(
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    onChanged: _searchPlaces,
                    decoration: InputDecoration(
                      labelText: 'Search for location',
                      hintText: 'Enter address or place name',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _placeResults = []);
                        },
                      )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.only(top: 8.0),
                      child: CircularProgressIndicator(),
                    ),
                ],
              ),
            ),

            // Autocomplete Results
            if (_placeResults.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _placeResults.length,
                    itemBuilder: (context, index) {
                      final place = _placeResults[index];

                      return ListTile(
                        leading: const Icon(Icons.location_on),
                        title: Text(
                          place.description ?? "",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => _selectPlace(place),
                      );
                    },
                  ),
                ),
              ),

            const SizedBox(height: 16),

            // Map
            SizedBox(
              height: 400,
              child: Stack(
                children: [
                  GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: _selectedLocation,
                      zoom: 15,
                    ),
                    onMapCreated: (controller) => _mapController = controller,
                    markers: _markers,
                    circles: _circles,
                    onTap: (pos) async {
                      setState(() {
                        _selectedLocation = pos;
                        _updateMap();
                      });

                      await _updateAddressFromCoordinates();
                    },
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    mapType: _currentMapType,
                  ),

                  Positioned(
                    top: 16,
                    right: 16,
                    child: FloatingActionButton(
                      mini: true,
                      onPressed: _getCurrentLocation,
                      child: const Icon(Icons.my_location),
                    ),
                  ),

                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Text(
                        'Tap on map or drag marker to adjust location',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Office Details Form
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Office Name',
                      prefixIcon: Icon(Icons.business),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: _addressController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      prefixIcon: Icon(Icons.location_on),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: _radiusController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _updateMap(),
                    decoration: const InputDecoration(
                      labelText: 'Geofence Radius (meters)',
                      prefixIcon: Icon(Icons.radar),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 32),

                  CustomButton(
                    text: widget.office != null
                        ? 'Update Office'
                        : 'Add Office',
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _radiusController.dispose();
    _searchController.dispose();
    _mapController?.dispose();
    super.dispose();
  }
}*//*


*/
/*
class ManageOfficeScreen extends StatefulWidget {
  final dynamic office;

  const ManageOfficeScreen({super.key, this.office});

  @override
  State<ManageOfficeScreen> createState() => _ManageOfficeScreenState();
}*//*


class _ManageOfficeScreenState extends State<ManageOfficeScreen> {
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _radiusController = TextEditingController(text: '100');

  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lngController = TextEditingController();

  LatLng _selectedLocation = const LatLng(23.2599, 77.4126);

  GoogleMapController? _mapController;

  Set<Marker> _markers = {};
  Set<Circle> _circles = {};

  @override
  void initState() {
    super.initState();

    if (widget.office != null) {
      _nameController.text = widget.office!.name;
      _addressController.text = widget.office!.address;
      _radiusController.text = widget.office!.radius.toString();

      _selectedLocation = LatLng(
        widget.office!.latitude,
        widget.office!.longitude,
      );

      _latController.text = widget.office!.latitude.toString();
      _lngController.text = widget.office!.longitude.toString();
    } else {
      _getCurrentLocation();
    }

    _updateMap();
  }

  // 🌐 Open external website for lat/lng
  Future<void> _openMapWebsite() async {
    final Uri url = Uri.parse("https://www.latlong.net");

    if (!await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    )) {
      throw "Could not open map website";
    }
  }

  // 📍 Get current location
  Future<void> _getCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _selectedLocation = LatLng(position.latitude, position.longitude);

        _latController.text = position.latitude.toString();
        _lngController.text = position.longitude.toString();

        _updateMap();
      });

      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(_selectedLocation, 15),
      );
    } catch (e) {
      debugPrint("Location error: $e");
    }
  }

  // 📍 Update from manual input
  void _updateFromLatLngInput() {
    final lat = double.tryParse(_latController.text);
    final lng = double.tryParse(_lngController.text);

    if (lat == null || lng == null) return;

    setState(() {
      _selectedLocation = LatLng(lat, lng);
      _updateMap();
    });

    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(_selectedLocation, 15),
    );
  }

  // 📍 Update map marker + circle
  void _updateMap() {
    final radius = double.tryParse(_radiusController.text) ?? 100;

    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId('office'),
          position: _selectedLocation,
          draggable: true,
          onDragEnd: (pos) {
            setState(() {
              _selectedLocation = pos;

              _latController.text = pos.latitude.toString();
              _lngController.text = pos.longitude.toString();

              _updateMap();
            });
          },
        ),
      };

      _circles = {
        Circle(
          circleId: const CircleId('radius'),
          center: _selectedLocation,
          radius: radius,
          fillColor: Colors.blue.withOpacity(0.2),
          strokeColor: Colors.blue,
          strokeWidth: 2,
        ),
      };
    });
  }

  // 📍 Save office
  Future<void> _save() async {
    final provider = Provider.of(context, listen: false);

    final office = {
      "name": _nameController.text,
      "address": _addressController.text,
      "latitude": _selectedLocation.latitude,
      "longitude": _selectedLocation.longitude,
      "radius": double.tryParse(_radiusController.text) ?? 100,
    };

    if (!mounted) return;
    Navigator.pop(context, office);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.office != null ? "Edit Office" : "Add Office"),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _getCurrentLocation,
          )
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            // 🌐 OPEN MAP BUTTON
            Padding(
              padding: const EdgeInsets.all(12),
              child: ElevatedButton.icon(
                onPressed: _openMapWebsite,
                icon: const Icon(Icons.map),
                label: const Text("Open Map (Get Lat/Lng)"),
              ),
            ),

            // 📍 LAT LNG INPUTS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  TextField(
                    controller: _latController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Latitude",
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => _updateFromLatLngInput(),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: _lngController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Longitude",
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => _updateFromLatLngInput(),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 🗺️ MAP
            SizedBox(
              height: 350,
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: _selectedLocation,
                  zoom: 15,
                ),
                onMapCreated: (c) => _mapController = c,
                markers: _markers,
                circles: _circles,
                onTap: (pos) {
                  setState(() {
                    _selectedLocation = pos;

                    _latController.text = pos.latitude.toString();
                    _lngController.text = pos.longitude.toString();

                    _updateMap();
                  });
                },
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
              ),
            ),

            const SizedBox(height: 20),

            // 📝 FORM
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: "Office Name",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: _addressController,
                    decoration: const InputDecoration(
                      labelText: "Address",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  TextField(
                    controller: _radiusController,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => _updateMap(),
                    decoration: const InputDecoration(
                      labelText: "Radius (meters)",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _save,
                      child: Text(
                        widget.office != null ? "Update Office" : "Add Office",
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _radiusController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _mapController?.dispose();
    super.dispose();
  }
}*/
