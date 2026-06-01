import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_transition/page_transition.dart';
import 'package:udaan_bharo/pages/dashboard_page.dart';
import 'package:udaan_bharo/pages/flight_detail_page.dart';
import 'package:udaan_bharo/pages/login_page.dart';
import 'package:udaan_bharo/pages/search_result_page.dart';
import 'package:udaan_bharo/pages/splash_screen.dart';
import 'package:udaan_bharo/storage/shared_preferences.dart';
import 'package:udaan_bharo/utils/constants.dart';
import 'package:udaan_bharo/utils/routes.dart';
import 'package:udaan_bharo/viewmodels/flight_viewmodel.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  DartPluginRegistrant.ensureInitialized();
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.edgeToEdge,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    MyConstants(context);
    MySharedPreferences().init();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FlightViewmodel()),
      ],
      child: MaterialApp(
        theme: ThemeData(
          primarySwatch: Colors.blue,
          fontFamily: GoogleFonts.lato().fontFamily,
          textTheme: GoogleFonts.latoTextTheme(),
        ),
        debugShowCheckedModeBanner: false,
        initialRoute: "/",

        // ── Lock font scale across entire app ──────────────────────────
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.noScaling,
            ),
            child: child!,
          );
        },
        // ───────────────────────────────────────────────────────────────

        routes: {
          "/": (context) => const SplashScreen(),
        },
        onGenerateRoute: (settings) {
          dynamic args = settings.arguments;
          if (kDebugMode) {
            print(settings.name);
            print(args ?? "args=null");
          }

          switch (settings.name) {
            case MyRoutes.homeRoute:
              return PageTransition(
                  child: const DashboardPage(),
                  type: PageTransitionType.rightToLeft);
            case MyRoutes.loginRoute:
              return PageTransition(
                  child: LoginPage(),
                  type: PageTransitionType.rightToLeft);
            case MyRoutes.searchRoute:
              return PageTransition(
                  child: SearchResultPage(data: args),
                  type: PageTransitionType.rightToLeft);
            case MyRoutes.flightDetailRoute:
              return PageTransition(
                  child: FlightDetailPage(data: args),
                  type: PageTransitionType.rightToLeft);
            default:
              if (kDebugMode) {
                print('Unknown route: ${settings.name}');
              }
              return null;
          }
        },
      ),
    );
  }
}