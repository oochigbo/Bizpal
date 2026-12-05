import 'dart:convert';
import 'package:http/http.dart' as http;

class AppUpdateService {
  static const String versionFile = 'version.json';

  Future<UpdateInfo?> checkForUpdate({
    required int currentBuildNumber,
  }) async {
    try {
      final uri = Uri.base.resolve(versionFile).replace(
        queryParameters: {
          'check': DateTime.now().millisecondsSinceEpoch.toString(),
        },
      );

      final response = await http.get(
        uri,
        headers: {
          'Cache-Control': 'no-cache, no-store, must-revalidate',
          'Pragma': 'no-cache',
          'Expires': '0',
        },
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        return null;
      }

      final data = jsonDecode(response.body);

      if (data is! Map<String, dynamic>) return null;

      // Safe parsing - no crash if buildNumber na String or e miss
      final int latestBuildNumber =
          int.tryParse(data['buildNumber'].toString()) ?? 0;

      if (latestBuildNumber <= 0) return null;

      if (latestBuildNumber > currentBuildNumber) {
        return UpdateInfo(
          version: data['version']?.toString() ?? 'New version',
          buildNumber: latestBuildNumber,
          releaseNotes: data['releaseNotes']?.toString() ?? '',
          forceUpdate: data['forceUpdate'] == true,
          downloadUrl: data['downloadUrl']?.toString() ?? '',
        );
      }

      return null;
    } catch (e) {
      print('Bizpal update check failed: $e');
      return null;
    }
  }
}

class UpdateInfo {
  final String version;
  final int buildNumber;
  final String releaseNotes;
  final bool forceUpdate;
  final String downloadUrl;

  UpdateInfo({
    required this.version,
    required this.buildNumber,
    required this.releaseNotes,
    required this.forceUpdate,
    this.downloadUrl = '',
  });
}
