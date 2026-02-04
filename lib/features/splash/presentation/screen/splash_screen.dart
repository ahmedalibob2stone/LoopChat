
import 'package:flutter/material.dart';
import 'dart:async';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/routes/page_routes.dart';



class SplashScreen extends StatefulWidget {
  final Duration delay;
  const SplashScreen({Key? key, this.delay = const Duration(seconds: 10)}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) {
        Navigator.pushReplacementNamed(context, PageRouter.checkUser);
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: screenHeight * 0.2),

            Center(
              child: Image(
                image: AssetImage('assets/images/logo_image.png'),
                height: screenHeight * 0.2,
                width: screenHeight * 0.2,
                fit: BoxFit.contain,
              ),
            ),
            Spacer(flex: 2),

            Padding(
              padding: EdgeInsets.only(bottom: screenHeight * 0.20),
              child: CircularProgressIndicator(

                color: AppColors.kkPrimaryColor,
              ),
            )
          ],
        ),
      ),
    );
  }
}