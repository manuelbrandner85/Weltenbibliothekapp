// App-wide Riverpod providers for the long-lived ChangeNotifier services.
//
// Single state-management solution: everything goes through Riverpod
// (the legacy `provider` package is no longer used). The service
// is a process-wide singleton, so the provider simply exposes that instance.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/onboarding_service.dart';

/// Onboarding progress (current step, completed, skipped).
final onboardingServiceProvider =
    ChangeNotifierProvider<OnboardingService>((ref) => OnboardingService());
