// App-wide Riverpod providers for the long-lived ChangeNotifier services.
//
// Single state-management solution: everything goes through Riverpod
// (the legacy `provider` package is no longer used). Both services are
// process-wide singletons, so the providers simply expose that instance.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/onboarding_service.dart';
import '../services/theme_service.dart';

/// Dark/light theme mode (toggle in profile settings).
final themeServiceProvider =
    ChangeNotifierProvider<ThemeService>((ref) => ThemeService());

/// Onboarding progress (current step, completed, skipped).
final onboardingServiceProvider =
    ChangeNotifierProvider<OnboardingService>((ref) => OnboardingService());
