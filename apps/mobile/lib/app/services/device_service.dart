import 'dart:io';

import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../custom_widgets/dialogs.dart';

/// Everything that talks to the phone itself: camera, gallery, calls, maps,
/// location, PDFs and sharing. Screens call these instead of using the
/// plugins directly, so the error messages stay the same across the app.
///
/// Every method returns null / false when the user cancels or something
/// fails, and shows a toast when the user should know why.
class DeviceService {
  DeviceService._();

  static final _picker = ImagePicker();

  // Photos and videos

  /// Opens the phone camera and returns the photo path.
  static Future<String?> takePhoto({bool front = false}) async {
    try {
      final file = await _picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: front ? CameraDevice.front : CameraDevice.rear,
        maxWidth: 1600,
        imageQuality: 82,
      );
      return file?.path;
    } catch (e) {
      _explain(e, 'camera');
      return null;
    }
  }

  /// Opens the gallery and returns one photo path.
  static Future<String?> pickPhoto() async {
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 1600, imageQuality: 82);
      return file?.path;
    } catch (e) {
      _explain(e, 'photos');
      return null;
    }
  }

  /// Opens the gallery and returns up to [limit] photo paths.
  static Future<List<String>> pickPhotos({int limit = 5}) async {
    if (limit <= 0) return [];
    try {
      if (limit == 1) {
        final one = await pickPhoto();
        return one == null ? [] : [one];
      }
      final files = await _picker.pickMultiImage(maxWidth: 1600, imageQuality: 82, limit: limit);
      return files.take(limit).map((f) => f.path).toList();
    } catch (e) {
      _explain(e, 'photos');
      return [];
    }
  }

  /// Records a short video with the phone camera.
  static Future<String?> recordVideo({int maxSeconds = 30}) async {
    try {
      final file = await _picker.pickVideo(source: ImageSource.camera, maxDuration: Duration(seconds: maxSeconds));
      return file?.path;
    } catch (e) {
      _explain(e, 'camera');
      return null;
    }
  }

  /// Asks "Camera or gallery?" and returns the chosen photo.
  static Future<String?> photoFromCameraOrGallery({String title = 'Add a photo'}) async {
    final choice = await AppSheets.choose(
      title: title,
      options: const ['Take a photo', 'Choose from gallery'],
      initial: 0,
      actionText: 'Continue',
    );
    if (choice == null) return null;
    return choice == 0 ? takePhoto() : pickPhoto();
  }

  /// Saves a photo (asset or file) to the phone gallery.
  static Future<bool> saveToGallery(String path) async {
    try {
      if (!await Gal.hasPermission() && !await Gal.requestPermission()) {
        AppToast.show('Allow photo access to save images.', error: true);
        return false;
      }
      if (path.startsWith('assets/')) {
        final data = await rootBundle.load(path);
        await Gal.putImageBytes(data.buffer.asUint8List(), name: 'needora_${DateTime.now().millisecondsSinceEpoch}');
      } else {
        await Gal.putImage(path);
      }
      return true;
    } catch (_) {
      AppToast.show('Could not save the photo. Please try again.', error: true);
      return false;
    }
  }

  // Calls, messages and maps

  /// Opens the dialer with [number] filled in.
  static Future<bool> call(String number) => _open(Uri(scheme: 'tel', path: number), 'Could not open the dialer.');

  /// Opens the SMS app with a ready message.
  static Future<bool> sms(String number, String message) =>
      _open(Uri(scheme: 'sms', path: number, queryParameters: {'body': message}), 'Could not open messages.');

  /// Opens Google Maps with directions to [destination].
  static Future<bool> directions(String destination) => _open(
        Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': destination, 'travelmode': 'driving'}),
        'Could not open maps.',
      );

  /// Opens a place on the map.
  static Future<bool> showOnMap(String place) =>
      _open(Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': place}), 'Could not open maps.');

  /// Opens a web page in the browser, e.g. the payment page.
  static Future<bool> openLink(String url) => _open(Uri.parse(url), 'Could not open the page.');

  /// Opens this app's page in the phone settings.
  static Future<bool> openSettings() => openAppSettings();

  static Future<bool> _open(Uri uri, String error) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) AppToast.show(error, error: true);
      return ok;
    } catch (_) {
      AppToast.show(error, error: true);
      return false;
    }
  }

  // Location

  /// Current GPS position, asking for permission when needed.
  static Future<Position?> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      AppToast.show('Turn on location (GPS) on your phone first.', error: true);
      return null;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      AppToast.show('Location permission was not given. You can enter the address by hand.', error: true);
      return null;
    }
    if (permission == LocationPermission.deniedForever) {
      final open = await AppDialogs.confirm(
        title: 'Location is blocked',
        message: 'Needora needs location to find professionals near you. Allow it in the phone settings.',
        confirmText: 'Open settings',
        cancelText: 'Not now',
      );
      if (open) await Geolocator.openAppSettings();
      return null;
    }
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)),
      );
    } catch (_) {
      // A cached fix is still better than nothing indoors.
      final last = await Geolocator.getLastKnownPosition();
      if (last == null) AppToast.show('Could not find your location. Try again near a window.', error: true);
      return last;
    }
  }

  /// Current address as readable text, e.g. "Block 7, Farid Town, Sahiwal".
  static Future<String?> currentAddress() async {
    final position = await currentPosition();
    if (position == null) return null;
    try {
      final places = await Geocoding().placemarkFromCoordinates(position.latitude, position.longitude);
      if (places.isNotEmpty) {
        final p = places.first;
        // House + street, area, city. Skip empty, plus-codes and repeats.
        final street = [p.subThoroughfare, p.thoroughfare].whereType<String>().where((x) => x.isNotEmpty).join(' ');
        final parts = <String>[];
        for (final part in [street, p.subLocality, p.locality]) {
          final text = part?.trim() ?? '';
          if (text.isEmpty || text.contains('+')) continue;
          if (parts.any((x) => x.contains(text) || text.contains(x))) continue;
          parts.add(text);
        }
        if (parts.isNotEmpty) return parts.join(', ');
      }
    } catch (_) {
      // No geocoder on this phone or no internet: fall back to coordinates.
    }
    return '${position.latitude.toStringAsFixed(5)}, ${position.longitude.toStringAsFixed(5)}';
  }

  // Sharing and documents

  static Future<void> shareText(String text, {String? subject}) async {
    try {
      await SharePlus.instance.share(ShareParams(text: text, subject: subject));
    } catch (_) {
      AppToast.show('Could not open sharing.', error: true);
    }
  }

  /// Builds a simple one page PDF (title, label/value rows, footer), saves it
  /// on the phone and opens it in the PDF viewer.
  static Future<String?> openPdf({
    required String fileName,
    required String title,
    String? subtitle,
    required List<(String, String)> rows,
    String? footer,
  }) async {
    try {
      final doc = pw.Document();
      const navy = PdfColor.fromInt(0xFF011C3C);
      const blue = PdfColor.fromInt(0xFF006DFC);
      const grey = PdfColor.fromInt(0xFF8193A8);
      // MultiPage so long exports (all jobs and payments) flow onto more pages.
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          footer: footer == null
              ? null
              : (context) => pw.Text(
                    '$footer   Page ${context.pageNumber} of ${context.pagesCount}',
                    style: const pw.TextStyle(fontSize: 9, color: grey),
                  ),
          build: (context) => [
            pw.Text('Needora', style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold, color: blue)),
            pw.SizedBox(height: 4),
            pw.Text('Your problem. Our AI. Real solutions.', style: const pw.TextStyle(fontSize: 10, color: grey)),
            pw.SizedBox(height: 28),
            pw.Text(title, style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: navy)),
            if (subtitle != null) ...[
              pw.SizedBox(height: 4),
              pw.Text(subtitle, style: const pw.TextStyle(fontSize: 11, color: grey)),
            ],
            pw.SizedBox(height: 20),
            for (final (label, value) in rows)
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 9),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: PdfColor.fromInt(0xFFE2E8F0))),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Expanded(child: pw.Text(label, style: const pw.TextStyle(fontSize: 12, color: grey))),
                    pw.SizedBox(width: 16),
                    pw.Expanded(
                      child: pw.Text(
                        value,
                        textAlign: pw.TextAlign.right,
                        style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: navy),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$fileName.pdf');
      await file.writeAsBytes(await doc.save());
      final result = await OpenFilex.open(file.path, type: 'application/pdf');
      if (result.type != ResultType.done) {
        // No PDF viewer installed: let the user send it somewhere instead.
        await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], subject: title));
      }
      return file.path;
    } catch (_) {
      AppToast.show('Could not create the PDF. Please try again.', error: true);
      return null;
    }
  }

  static void _explain(Object e, String what) {
    final code = e is PlatformException ? e.code : '';
    if (code.contains('denied') || code.contains('access')) {
      AppToast.show('Allow $what access in the phone settings to continue.', error: true);
    } else {
      AppToast.show('Could not open the $what. Please try again.', error: true);
    }
  }
}
