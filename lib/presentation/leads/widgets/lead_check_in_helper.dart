import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:xeno_crm_flutter/application/leads/lead_check_in_bloc.dart';
import 'package:xeno_crm_flutter/di/injection.dart';
import 'package:xeno_crm_flutter/infrastructure/core/storage_service.dart';
import 'package:xeno_crm_flutter/presentation/widgets/common/global_loader.dart';

Future<void> performLeadCheckIn({
  required BuildContext context,
  required int customerId,
  required bool isCheckIn,
  String? leadName,
}) async {
  try {
    GlobalLoader.showLoader(context);

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (context.mounted) {
          GlobalLoader.stopLoader(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Location permission denied')),
          );
        }
        return;
      }
    }

    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    Position position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      ).timeout(const Duration(seconds: 10));
    } catch (e) {
      log('Timeout or error getting current position: $e');
      position = await Geolocator.getLastKnownPosition() ??
          Position(
            longitude: 0,
            latitude: 0,
            timestamp: DateTime.now(),
            accuracy: 0,
            altitude: 0,
            heading: 0,
            speed: 0,
            speedAccuracy: 0,
            altitudeAccuracy: 0,
            headingAccuracy: 0,
          );
    }

    final double lat = position.latitude;
    final double lon = position.longitude;

    if (lat == 0.0 || lon == 0.0) {
      if (context.mounted) {
        GlobalLoader.stopLoader(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not capture location')),
        );
      }
      return;
    }

    String address = "Lat: $lat, Long: $lon";
    try {
      final List<Placemark> placemarks =
          await placemarkFromCoordinates(lat, lon);
      if (placemarks.isNotEmpty) {
        final Placemark place = placemarks.first;
        address = [
          place.name,
          place.street,
          place.subLocality,
          place.locality,
          place.postalCode,
          place.administrativeArea,
        ].where((e) => e != null && e.isNotEmpty).join(', ');
      }
    } catch (e) {
      log('Error fetching address: $e');
    }

    final String userId = sl<StorageService>().userId;

    final Map<String, dynamic> body = {
      "Location": address,
      "Lead_Id": customerId,
      "UserDetail_Id": int.tryParse(userId) ?? 0,
      "CheckoutData": isCheckIn ? 1 : 0,
      "latitude": lat.toString(),
      "longitude": lon.toString(),
      "Latitude": lat.toString(),
      "Longitude": lon.toString(),
    };

    if (!isCheckIn) {
      body["checkout_latitude"] = lat.toString();
      body["checkout_longitude"] = lon.toString();
      body["Checkout_Latitude"] = lat.toString();
      body["Checkout_Longitude"] = lon.toString();
      body["checkout_location"] = address;
    } else {
      body["checkin_location"] = address;
    }

    if (context.mounted) {
      GlobalLoader.stopLoader(context);
      context.read<LeadCheckInBloc>().add(SaveLeadCheckInEvent(
            payload: body,
            customerId: customerId,
            isCheckIn: isCheckIn,
          ));
    }
  } catch (e) {
    if (context.mounted) {
      GlobalLoader.stopLoader(context);
    }
    log('Error in performLeadCheckIn: $e');
  }
}
