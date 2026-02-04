import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/presentation/logic/app_lifecycle_controller.dart';
import 'common/contact/providers/shared_preference_provider.dart';
import 'core/routes/app_router.dart';
import 'firebase_options.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/splash/presentation/screen/splash_screen.dart';
import 'dart:io';

import 'features/settings/presentation/provider/privacy/app lock/data/provider.dart';
import 'features/settings/presentation/screan/settings/privacy/app lock/app_lock_gate.dart';
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();



void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!Platform.environment.containsKey('FLUTTER_TEST')) {
  }

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final sharedPreferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const MyAppWrapper(),
    ),
  );

}

class MyAppWrapper extends ConsumerStatefulWidget  {
  const MyAppWrapper({super.key});

  @override
  ConsumerState<MyAppWrapper> createState() => _MyAppWrapperState();

}

//784153236
class _MyAppWrapperState extends ConsumerState<MyAppWrapper> {
  late AppLifecycleController appLifecycleController;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      appLifecycleController = AppLifecycleController(
        ref: ref,
        navigatorKey: navigatorKey,
      );
      appLifecycleController.initListeners();
    });
  }
  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final repository = ref.read(appLockRepositoryProvider);

        return FutureBuilder<bool>(
          future: repository.isAppLockEnabled(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const MaterialApp(
                home: Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                ),
              );
            }

            final showLock = snapshot.data!;

            return MyApp(showLock: showLock);
          },
        );
      },
    );
  }
}

class MyApp extends StatelessWidget {
  final bool showLock;

  const MyApp({super.key, required this.showLock});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,

      debugShowCheckedModeBanner: false,
      title: 'Loop Chat',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      onGenerateRoute: OnGenerateRoutes.route,
      home: showLock ? const AppLockGate() : const SplashScreen(),

      routes: {
        '/home': (_) => const SplashScreen(),
      },
    );
  }
}
