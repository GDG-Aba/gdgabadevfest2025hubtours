import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/firebase_options.dart';
import 'package:maxplug/utils/theme.dart';
import 'router/app_router.dart';
import 'utils/locator.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// 🔑 Must be a top-level function, but ensure Firebase is initialized first
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Ensure Firebase is initialized for background messages
  await Firebase.initializeApp();
}

void notificationTapBackground(NotificationResponse notificationResponse) {
  // You must handle the response here.
  // You might want to navigate the user or log the payload.
  print(
    'Notification tap background handler tapped. Payload: ${notificationResponse.payload}',
  );
  // Implement navigation logic here if needed.
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // manage background messages and push notifications
  // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // // Call the post-initialization setup helper
  // await FirebaseService.postInitializationSetup(localNotifications);

  // // 3. 🔑 Foreground message handler: NOW it's safe to use FirebaseMessaging.onMessage
  // FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  //   print(
  //     "📩 Foreground notification received: ${message.notification?.title}",
  //   );

  //   // Use the initialized service instance
  //   localNotifications.showNotification(
  //     imageAssetPath: 'assets/images/logo.png',
  //     message
  //         .notification
  //         .hashCode, // Use a unique ID like hashcode or a counter
  //     message.notification?.title ?? 'New Notification',
  //     message.notification?.body ?? '',
  //   );
  // });

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  await setUpLocator();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => MyAppState();
}

class MyAppState extends ConsumerState<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        debugPrint('App resumed');
        break;
      case AppLifecycleState.paused:
        debugPrint('App paused');
        break;
      case AppLifecycleState.inactive:
        debugPrint('App inactive');
        break;
      case AppLifecycleState.detached:
        debugPrint('App detached');
        break;
      case AppLifecycleState.hidden:
        debugPrint('App hidden');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return ScreenUtilInit(
      designSize: const Size(393, 830),
      useInheritedMediaQuery: true,
      minTextAdapt: true,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.0)),
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            themeMode: ThemeMode.system,
            routerConfig: router,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            restorationScopeId: 'maxplug_root',
          ),
        );
      },
    );
  }
}
