import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_snackbar.dart';

/// Reusable GPS coordinate detector and Google Maps deep-link helper.
abstract final class LocationHelper {
  /// Requests location permission if needed and returns `(latitude, longitude)`,
  /// or `null` with a clean snackbar message if unavailable/denied.
  static Future<(double, double)?> detectCurrentCoordinates() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        AppSnackbar.info(
          'Please enable GPS / Location Services on your device.',
        );
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        AppSnackbar.info(
          'Location permission denied. You can still type the shoot site location manually.',
        );
        return null;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );
      return (position.latitude, position.longitude);
    } catch (e) {
      AppSnackbar.info(
        'Could not auto-detect GPS coordinates. You can enter the site name manually.',
      );
      return null;
    }
  }

  /// Opens a Google Maps URL (or builds one from `lat, lng` / `query`) externally.
  static Future<void> openInMaps({
    String? mapsUrl,
    double? latitude,
    double? longitude,
    String? locationQuery,
  }) async {
    String? targetUrl = mapsUrl?.trim();
    if (targetUrl == null || targetUrl.isEmpty) {
      if (latitude != null && longitude != null) {
        targetUrl = 'https://www.google.com/maps?q=$latitude,$longitude';
      } else if (locationQuery != null && locationQuery.trim().isNotEmpty) {
        final encoded = Uri.encodeComponent(locationQuery.trim());
        targetUrl = 'https://www.google.com/maps/search/?api=1&query=$encoded';
      }
    }

    if (targetUrl == null || targetUrl.isEmpty) {
      AppSnackbar.info('No map coordinates available for this location.');
      return;
    }

    final uri = Uri.tryParse(targetUrl);
    if (uri == null) return;

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        AppSnackbar.error('Could not open Maps application.');
      }
    } catch (_) {
      AppSnackbar.error('Could not open Maps application.');
    }
  }
}
