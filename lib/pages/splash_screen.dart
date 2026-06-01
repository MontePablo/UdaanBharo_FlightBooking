import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:google_fonts/google_fonts.dart';
import '../storage/shared_preferences.dart';
import '../utils/constants.dart';
import '../utils/routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _isReady = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _isReady = true;
      });

    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isReady) {
      // Nothing will show until after first frame is complete
      return const Scaffold(
      );
    }

    Timer(const Duration(milliseconds: 2500), () {
      MySharedPreferences().isLoggedIn().then((value){
        if (mounted) {
          if(value=="true") {
            Navigator.pushReplacementNamed(context, MyRoutes.homeRoute);
          } else {
            Navigator.pushReplacementNamed(context, MyRoutes.loginRoute);
          }
        }
      });
      Navigator.pushReplacementNamed(context, MyRoutes.loginRoute);
    });
    return Scaffold(
      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: MyConstants.sh * 0.08),

            SizedBox(
              height: MyConstants.sh * 0.32,
              child: Lottie.asset(
                'assets/anims/splash_animation.json',
                fit: BoxFit.contain,
              ),
            ),

            SizedBox(height: MyConstants.sh * 0.05),

            SizedBox(
              height: MyConstants.sh * 0.18,
              child: Lottie.asset(
                'assets/anims/loading_finished.json',
                fit: BoxFit.contain,
              ),
            ),

            SizedBox(height: MyConstants.sh * 0.04),

            Text(
              "Udaan Bharo",
              style: GoogleFonts.adamina(
                fontSize: MyConstants.sh * 0.025,
                fontWeight: FontWeight.bold,
                color: Colors.blueAccent.shade400,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
