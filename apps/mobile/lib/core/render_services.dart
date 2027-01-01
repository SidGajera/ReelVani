import 'dart:async';

/// Notification permission + FCM token provider (triggered in F5 with plain reason).
abstract interface class NotificationPermissionService {
  Future<({bool granted, String? fcmToken})> requestPermissionAndGetToken();
}

class UnconfiguredNotificationPermissionService implements NotificationPermissionService {
  const UnconfiguredNotificationPermissionService();

  @override
  Future<({bool granted, String? fcmToken})> requestPermissionAndGetToken() async =>
      (granted: false, fcmToken: null);
}

/// Downloads exported media into app storage and saves to gallery via Android MediaStore
/// (requires ZERO storage permission on Android 10+).
abstract interface class GallerySaverService {
  Future<bool> downloadAndSaveToGallery({
    required String signedUrl,
    required String filename,
    required String mimeType,
  });
}

class UnconfiguredGallerySaverService implements GallerySaverService {
  const UnconfiguredGallerySaverService();

  @override
  Future<bool> downloadAndSaveToGallery({
    required String signedUrl,
    required String filename,
    required String mimeType,
  }) async =>
      false;
}

/// System share sheet wrapper (shares real file/URL; NEVER auto-posts to any platform).
abstract interface class SystemShareService {
  Future<void> shareToPlatform({
    required String platform,
    required String title,
    String? filePath,
    String? shareUrl,
  });

  Future<void> copyText(String text);
}

class UnconfiguredSystemShareService implements SystemShareService {
  const UnconfiguredSystemShareService();

  @override
  Future<void> shareToPlatform({
    required String platform,
    required String title,
    String? filePath,
    String? shareUrl,
  }) async {}

  @override
  Future<void> copyText(String text) async {}
}

/// Resolves an incoming FCM push payload to the right in-app route so tapping a push
/// opens the right project / render progress screen.
String? routeForPushPayload(Map<String, dynamic> data) {
  final jobId = (data['job_id'] as String?)?.trim();
  final projectId = (data['project_id'] as String?)?.trim();
  final state = (data['state'] as String?)?.trim().toLowerCase();
  if (jobId != null && jobId.isNotEmpty) {
    if (state == 'done') {
      return '/ready/$jobId${(projectId != null && projectId.isNotEmpty) ? '?projectId=$projectId' : ''}';
    }
    return '/progress/$jobId${(projectId != null && projectId.isNotEmpty) ? '?projectId=$projectId' : ''}';
  }
  if (projectId != null && projectId.isNotEmpty) {
    return '/editor/$projectId';
  }
  return null;
}
