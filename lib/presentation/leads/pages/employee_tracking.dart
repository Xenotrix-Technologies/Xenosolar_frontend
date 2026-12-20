import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:xeno_crm_flutter/constants/app_colors.dart';
import 'package:xeno_crm_flutter/constants/app_styles.dart';

class EmployeeTracking extends StatefulWidget {
  const EmployeeTracking({super.key});

  @override
  State<EmployeeTracking> createState() => _EmployeeTrackingState();
}

class _EmployeeTrackingState extends State<EmployeeTracking> {
  final MapController mapController = MapController();
  StreamSubscription<Position>? _positionStreamSubscription;
  String? selectedFromDate;
  String? selectedToDate;
  List<LatLng> latLng = [
    const LatLng(26.907524, 75.739639),
    const LatLng(12.120000, 76.680000),
    const LatLng(24.879999, 74.629997),
    const LatLng(16.994444, 73.300003),
  ];
  @override
  void initState() {
    super.initState();
    _initializeLocation();
    _startLocationUpdates();
  }

  final List<LatLng> routePoints = [];

  void _startLocationUpdates() {
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: locationSettings,
    ).listen((Position position) {
      setState(() {
        mapController.move(latLng[0], mapController.camera.zoom);
      });
    });
  }

  Future<void> _initializeLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    try {
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return;
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return;
      }

      _startLocationUpdates();
    } catch (e) {
      print('Error initializing location: $e');
    }
  }

  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: !AppStyles.isWebScreen(context)
          ? AppBar(
              surfaceTintColor: AppColors.scaffoldColor,
              backgroundColor: AppColors.whiteColor,
              title: const Text(
                'Employee Tracking',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              initialCenter: latLng[0],
              initialZoom: 8.0,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c'],
              ),
              MarkerLayer(
                markers: [
                  ...latLng.map(
                    (e) => Marker(
                      point: e,
                      width: 40.0,
                      height: 40.0,
                      child: Tooltip(
                        preferBelow: false,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                            boxShadow: const [
                              BoxShadow(
                                  color: AppColors.surfaceMuted,
                                  blurRadius: 3,
                                  spreadRadius: 4)
                            ],
                            color: AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(4)),
                        textStyle: const TextStyle(
                            color: AppColors.ink, fontWeight: FontWeight.w500),
                        message:
                            "Employee Name : Adam John \nAkshya Nagar 1st Block 1st Cross, Rammurthy nagar, Bangalore-560016",
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                              boxShadow: const [
                                BoxShadow(
                                    color: AppColors.surfaceMuted,
                                    blurRadius: 3,
                                    spreadRadius: 4)
                              ],
                              color: AppColors.surfaceLight,
                              borderRadius: BorderRadius.circular(4)),
                          child: Center(
                            child: Icon(
                              Icons.roofing_outlined,
                              color: AppColors.primaryBlue,
                              size: 30.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  SizedBox(
                    width: 200,
                    height: 60,
                    child: DropdownButtonFormField<String>(
                        items: const [
                          DropdownMenuItem(value: "1", child: Text("Adeeb")),
                          DropdownMenuItem(value: "2", child: Text("Nihal"))
                        ],
                        hint: Text(
                          "Select a staff",
                          style: TextStyle(
                              color: AppColors.greyMid,
                              fontWeight: FontWeight.w400),
                        ),
                        dropdownColor: AppColors.surfaceLight,
                        decoration: InputDecoration(
                            filled: true,
                            fillColor: AppColors.surfaceLight,
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(4),
                                borderSide: BorderSide.none)),
                        onChanged: (e) {}),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => onClickDate(context, isFromDate: true),
                    child: Container(
                      height: 45,
                      width: 200,
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(4)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Icon(
                            Icons.calendar_month,
                            color: AppColors.surfaceMuted,
                          ),
                          Text(
                            selectedFromDate ?? "From Date",
                            style: TextStyle(
                                color: selectedFromDate == null
                                    ? AppColors.greyMid
                                    : AppColors.ink,
                                fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => onClickDate(context),
                    child: Container(
                      height: 45,
                      width: 200,
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(4)),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Icon(
                            Icons.calendar_month,
                            color: AppColors.surfaceMuted,
                          ),
                          Text(
                            selectedToDate ?? "To Date",
                            style: TextStyle(
                                color: selectedToDate == null
                                    ? AppColors.greyMid
                                    : AppColors.ink,
                                fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          foregroundColor: AppColors.surfaceLight,
                          fixedSize: const Size(130, 45),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4))),
                      onPressed: () {},
                      child: const Text("Apply"))
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomRight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 32, right: 20),
                  decoration: BoxDecoration(
                      boxShadow: const [],
                      color: AppColors.greyMid,
                      borderRadius: BorderRadius.circular(4)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Locations",
                        style: TextStyle(
                            fontSize: 16,
                            color: AppColors.surfaceLight,
                            fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 18),
                      ...[
                        {
                          "name": "Adeeb",
                          "location":
                              "Akshya Nagar 1st Block 1st Cross, Rammurthy nagar, Bangalore-560016"
                        },
                        {
                          "name": "Adeeb",
                          "location":
                              "Akshya Nagar 1st Block 1st Cross, Rammurthy nagar, Bangalore-560016"
                        },
                      ].map(
                        (e) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  "Customer Name",
                                  style: TextStyle(
                                      fontSize: 16,
                                      color: AppColors.surfaceLight,
                                      fontWeight: FontWeight.w500),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  e["name"] ?? "",
                                  style: const TextStyle(
                                      fontSize: 16,
                                      color: AppColors.surfaceLight,
                                      fontWeight: FontWeight.w500),
                                )
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Text(
                                  "Location",
                                  style: TextStyle(
                                      fontSize: 16,
                                      color: AppColors.surfaceLight,
                                      fontWeight: FontWeight.w500),
                                ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width / 1.6,
                                  child: Text(
                                    e["location"] ?? "",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 16,
                                        color: AppColors.surfaceLight,
                                        fontWeight: FontWeight.w500),
                                  ),
                                )
                              ],
                            ),
                            const SizedBox(height: 10),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Future<void> onClickDate(BuildContext context,
      {bool isFromDate = false}) async {
    try {
      final DateTime? pickedDate = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime.now(),
      );

      if (pickedDate == null) return;

      final formattedDate = DateFormat('dd MMM yyyy').format(pickedDate);

      setState(() {
        if (isFromDate) {
          selectedFromDate = formattedDate;
        } else {
          selectedToDate = formattedDate;
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting date: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}
