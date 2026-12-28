import 'dart:async';
import 'dart:io';

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

final adMobPrivacyServiceProvider = Provider<AdMobPrivacyService>(
  (ref) => AdMobPrivacyService(),
);

/// Coordinates UMP consent, Apple's ATT permission, and AdMob startup.
///
/// No ad SDK initialization or ad request is allowed until this service has
/// completed the privacy flow. A failure never blocks the game; it only keeps
/// ads disabled for that launch when consent cannot be established.
class AdMobPrivacyService {
  Future<bool>? _initialization;
  bool _mobileAdsInitialized = false;

  bool get _isSupported => !kIsWeb && (Platform.isIOS || Platform.isAndroid);

  Future<bool> initialize() {
    if (!_isSupported) return Future<bool>.value(false);
    return _initialization ??= _initialize();
  }

  Future<bool> _initialize() async {
    await _updateConsentAndShowRequiredForm();
    if (Platform.isIOS) await _requestTrackingAuthorizationIfNeeded();

    final canRequestAds = await _canRequestAds();
    if (!canRequestAds) {
      debugPrint(
        'AdMob privacy: consent does not currently allow ad requests; '
        'continuing without ads.',
      );
      return false;
    }

    if (_mobileAdsInitialized) return true;
    try {
      await MobileAds.instance.initialize();
      _mobileAdsInitialized = true;
      debugPrint('AdMob privacy: Mobile Ads SDK initialized.');
      return true;
    } catch (error, stackTrace) {
      debugPrint('AdMob privacy: SDK initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
  }

  Future<void> _updateConsentAndShowRequiredForm() async {
    final update = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => update.complete(),
      (error) => update.completeError(error),
    );

    try {
      await update.future;
    } catch (error, stackTrace) {
      debugPrint('AdMob privacy: consent update failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      // UMP may still allow ads using valid consent from a previous session.
      return;
    }

    final form = Completer<void>();
    ConsentForm.loadAndShowConsentFormIfRequired((error) {
      if (error != null) {
        debugPrint(
          'AdMob privacy: required consent form failed: '
          '${error.errorCode} ${error.message}',
        );
      }
      form.complete();
    });
    await form.future;
  }

  Future<void> _requestTrackingAuthorizationIfNeeded() async {
    try {
      final status = await AppTrackingTransparency.trackingAuthorizationStatus;
      if (status != TrackingStatus.notDetermined) {
        debugPrint('AdMob privacy: ATT status is ${status.name}.');
        return;
      }

      // The call runs after the first Flutter frame and after any UMP form has
      // closed, so iOS has an active app with no competing permission dialog.
      final result =
          await AppTrackingTransparency.requestTrackingAuthorization();
      debugPrint('AdMob privacy: ATT request completed with ${result.name}.');
    } catch (error, stackTrace) {
      debugPrint('AdMob privacy: ATT request failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<bool> _canRequestAds() async {
    try {
      return await ConsentInformation.instance.canRequestAds();
    } catch (error, stackTrace) {
      debugPrint('AdMob privacy: canRequestAds check failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
  }

  Future<bool> isPrivacyOptionsRequired() async {
    if (!_isSupported) return false;
    try {
      return await ConsentInformation.instance
              .getPrivacyOptionsRequirementStatus() ==
          PrivacyOptionsRequirementStatus.required;
    } catch (error, stackTrace) {
      debugPrint('AdMob privacy: privacy-options check failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
  }

  Future<void> showPrivacyOptions() async {
    if (!_isSupported) return;
    final result = Completer<void>();
    ConsentForm.showPrivacyOptionsForm((error) {
      if (error != null) {
        debugPrint(
          'AdMob privacy: privacy-options form failed: '
          '${error.errorCode} ${error.message}',
        );
      }
      result.complete();
    });
    await result.future;
  }
}
