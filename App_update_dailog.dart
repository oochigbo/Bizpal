
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UpdateDialog extends StatelessWidget {
  final String latestVersion;
  final String updateUrl;
  final bool forceUpdate;

  const UpdateDialog({
    super.key,
    required this.latestVersion,
    required this.updateUrl,
    this.forceUpdate = false,
  });

  Future<void> _updateApp() async {
    final uri = Uri.tryParse(updateUrl);

    if (uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http')) {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !forceUpdate,
      child: AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Row(
          children: [
            Icon(
              Icons.system_update,
              color: Color(0xFF087F5B),
            ),
            SizedBox(width: 10),
            Expanded(child: Text('Bizpal Update Available')),
          ],
        ),
        content: Text(
          'A new version of Bizpal ($latestVersion) is available. '
          'Update now to enjoy the latest features and improvements.',
        ),
        actions: [
          if (!forceUpdate)
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Later'),
            ),
          ElevatedButton(
            onPressed: _updateApp,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF087F5B),
              foregroundColor: Colors.white,
            ),
            child: const Text('UPDATE NOW'),
          ),
        ],
      ),
    );
  }
}
