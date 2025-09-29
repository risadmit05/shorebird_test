import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class InternalUpdater {
  final ShorebirdUpdater _updater = ShorebirdUpdater();
  final String versionJsonUrl; // Internal JSON for hard update
  bool _isChecking = false;

  InternalUpdater({required this.versionJsonUrl});

  bool get isAvailable => _updater.isAvailable;

  // Check for patch updates
  Future<void> checkForPatch(BuildContext context) async {
    if (!isAvailable || _isChecking) return;
    _isChecking = true;

    try {
      final status = await _updater.checkForUpdate();
      switch (status) {
        case UpdateStatus.upToDate:
          _showBanner(context, 'App is up to date.');
          break;
        case UpdateStatus.outdated:
          _showBanner(
            context,
            'Patch available!',
            actionLabel: 'Download',
            onAction: () => downloadPatch(context),
          );
          break;
        case UpdateStatus.restartRequired:
          _showBanner(context, 'Patch installed. Please restart the app.');
          break;
        case UpdateStatus.unavailable:
          // Do nothing
          break;
      }
    } catch (e) {
      _showBanner(context, 'Error checking patch: $e');
    } finally {
      _isChecking = false;
    }
  }

  // Download the patch
  Future<void> downloadPatch(BuildContext context) async {
    _showBanner(context, 'Downloading patch...');
    try {
      await _updater.update();
      _showBanner(context, 'Patch installed. Restart app.');
    } catch (e) {
      _showBanner(context, 'Error downloading patch: $e');
    }
  }

  // Check for hard updates via JSON
  Future<void> checkForHardUpdate(BuildContext context) async {
    try {
      final info = await PackageInfo.fromPlatform();
      final response = await http.get(Uri.parse(versionJsonUrl));
      if (response.statusCode != 200) return;

      final data = jsonDecode(response.body);
      final minVersion = data['min_required_version'];
      final downloadUrl = data['download_url'];

      if (_isVersionLower(info.version, minVersion)) {
        _showForceUpdateDialog(context, downloadUrl);
      }
    } catch (e) {
      debugPrint('Hard update check error: $e');
    }
  }

  bool _isVersionLower(String current, String minRequired) {
    final currentParts = current.split('.').map(int.parse).toList();
    final minParts = minRequired.split('.').map(int.parse).toList();
    for (int i = 0; i < minParts.length; i++) {
      if (i >= currentParts.length) return true;
      if (currentParts[i] < minParts[i]) return true;
      if (currentParts[i] > minParts[i]) return false;
    }
    return false;
  }

  void _showForceUpdateDialog(BuildContext context, String downloadUrl) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Update Required'),
        content: const Text('Please install the latest version.'),
        actions: [
          TextButton(
            onPressed: () => launchUrl(Uri.parse(downloadUrl)),
            child: const Text('Download'),
          ),
        ],
      ),
    );
  }

  void _showBanner(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentMaterialBanner()
      ..showMaterialBanner(
        MaterialBanner(
          content: Text(message),
          actions: [
            if (actionLabel != null && onAction != null)
              TextButton(onPressed: onAction, child: Text(actionLabel)),
            TextButton(
              onPressed: () =>
                  ScaffoldMessenger.of(context).hideCurrentMaterialBanner(),
              child: const Text('Dismiss'),
            ),
          ],
        ),
      );
  }
}
