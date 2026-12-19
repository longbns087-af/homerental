import 'dart:math' as math;

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class DirectionsService {
  DirectionsService._();

  /// Computes straight-line distance in kilometers between two coordinates.
  static double distanceKm({
    required double fromLat,
    required double fromLng,
    required double toLat,
    required double toLng,
  }) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(toLat - fromLat);
    final dLng = _degToRad(toLng - fromLng);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(fromLat)) *
            math.cos(_degToRad(toLat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _degToRad(double deg) => deg * (math.pi / 180.0);

  /// Formats distance nicely for property cards and map previews.
  static String formatDistance(double km) {
    if (km < 1.0) {
      final meters = (km * 1000).round();
      return '${meters}m away';
    }
    return '${km.toStringAsFixed(1)} km away';
  }

  /// Estimates urban driving duration in minutes based on distance.
  static int estimatedDriveMinutes(double km) {
    final roadKm = km * 1.28; // Urban road winding factor
    return math.max(3, (roadKm / 0.55).round()); // ~33 km/h city average
  }

  /// Estimates walking duration in minutes based on distance.
  static int estimatedWalkMinutes(double km) {
    final walkKm = km * 1.18;
    return math.max(2, (walkKm / 0.08).round()); // ~4.8 km/h walking pace
  }

  /// Generates intermediate route polyline points for an in-app visual route preview.
  static List<LatLng> buildPreviewRoutePoints({
    required LatLng origin,
    required LatLng destination,
  }) {
    final midLat = (origin.latitude + destination.latitude) / 2;
    final midLng = (origin.longitude + destination.longitude) / 2;
    final dLat = destination.latitude - origin.latitude;
    final dLng = destination.longitude - origin.longitude;

    // Offset waypoints slightly to mimic city grid turns cleanly.
    final waypoint1 = LatLng(
      origin.latitude + dLat * 0.35,
      origin.longitude + dLng * 0.15,
    );
    final waypoint2 = LatLng(
      midLat + dLng * 0.08,
      midLng - dLat * 0.08,
    );
    final waypoint3 = LatLng(
      origin.latitude + dLat * 0.78,
      origin.longitude + dLng * 0.88,
    );

    return [origin, waypoint1, waypoint2, waypoint3, destination];
  }

  /// Builds a universal Google Maps turn-by-turn directions URL.
  static Uri buildGoogleMapsDirectionsUri({
    required double destinationLat,
    required double destinationLng,
    double? originLat,
    double? originLng,
    String travelMode = 'driving',
  }) {
    final params = <String, String>{
      'api': '1',
      'destination': '$destinationLat,$destinationLng',
      'travelmode': travelMode,
    };
    if (originLat != null && originLng != null) {
      params['origin'] = '$originLat,$originLng';
    }
    return Uri.https('www.google.com', '/maps/dir/', params);
  }

  /// Opens Google Maps (or browser fallback) for turn-by-turn navigation.
  static Future<bool> openGoogleMapsDirections({
    required double destinationLat,
    required double destinationLng,
    double? originLat,
    double? originLng,
    String travelMode = 'driving',
  }) async {
    final uri = buildGoogleMapsDirectionsUri(
      destinationLat: destinationLat,
      destinationLng: destinationLng,
      originLat: originLat,
      originLng: originLng,
      travelMode: travelMode,
    );
    return _launchExternal(uri);
  }

  static Future<bool> launchPhoneCall(String phoneNumber) async {
    final sanitized = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    return _launchExternal(Uri(scheme: 'tel', path: sanitized));
  }

  static Future<bool> launchSms(String phoneNumber, {String? body}) async {
    final sanitized = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    final uri = Uri(
      scheme: 'sms',
      path: sanitized,
      queryParameters: body != null ? {'body': body} : null,
    );
    return _launchExternal(uri);
  }

  static Future<bool> launchEmail({
    required String email,
    required String subject,
    required String body,
  }) async {
    final uri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': subject,
        'body': body,
      },
    );
    return _launchExternal(uri);
  }

  static Future<bool> _launchExternal(Uri uri) async {
    try {
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (_) {
      return false;
    }
  }
}
