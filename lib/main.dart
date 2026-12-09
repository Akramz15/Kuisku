import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_strings.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/deck_provider.dart';
import 'providers/history_provider.dart';
import 'providers/quiz_provider.dart';
import 'providers/settings_provider.dart';
import 'services/auth_service.dart';
import 'services/firebase_bootstrap.dart';
import 'services/firestore_service.dart';
import 'services/local_db_service.dart';
import 'services/preferences_service.dart';
import 'services/translation_service.dart';
import 'services/trivia_api_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseBootstrap.initialize(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final preferencesService = PreferencesService();
  final localDbService = LocalDbService();
  final firestoreService = FirestoreService();
  final authService = AuthService(
    firestoreService: firestoreService,
    preferencesService: preferencesService,
  );
  final triviaApiService = TriviaApiService(localDbService: localDbService);
  final translationService = TranslationService();

  runApp(
    KuisKuApp(
      preferencesService: preferencesService,
      localDbService: localDbService,
      firestoreService: firestoreService,
      authService: authService,
      triviaApiService: triviaApiService,
      translationService: translationService,
    ),
  );
}

class KuisKuApp extends StatelessWidget {
  const KuisKuApp({
    super.key,
    required this.preferencesService,
    required this.localDbService,
    required this.firestoreService,
    required this.authService,
    required this.triviaApiService,
    required this.translationService,
  });

  final PreferencesService preferencesService;
  final LocalDbService localDbService;
  final FirestoreService firestoreService;
  final AuthService authService;
  final TriviaApiService triviaApiService;
  final TranslationService translationService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<LocalDbService>.value(value: localDbService),
        Provider<TriviaApiService>.value(value: triviaApiService),
        ChangeNotifierProvider(
          create: (_) =>
              SettingsProvider(preferencesService: preferencesService),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authService: authService),
        ),
        ChangeNotifierProvider(
          create: (_) => DeckProvider(
            localDbService: localDbService,
            firestoreService: firestoreService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => HistoryProvider(
            localDbService: localDbService,
            firestoreService: firestoreService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => QuizProvider(
            triviaApiService: triviaApiService,
            translationService: translationService,
          ),
        ),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settings.themeMode,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: AppRoutes.onGenerateRoute,
          );
        },
      ),
    );
  }
}
