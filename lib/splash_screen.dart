import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'challengers_list_page.dart';
import 'counter_selection_page.dart';
import 'main_provider.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  // late SharedPreferences prefs;

  // Future<void> localDB() async {
  //   prefs = await SharedPreferences.getInstance();
  // }

  @override
  void initState() {
    // localDB();
    MainProvider mainPro =
    Provider.of<MainProvider>(context, listen: false);
    mainPro.fetchChallengeAmount();
    mainPro.fetchChallengers();

    Timer(const Duration(seconds: 3), () {

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          // builder: (context) => ChallengersListPage(),
          builder: (context) => const CounterSelectionPage(),
        ),
      );

    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;
    var height = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Consumer<MainProvider>(
        builder: (context2, val, child) {
          return SizedBox(
            height: height,
            width: width,
            child: Column(
              children: [
                SizedBox(height: height/6),
                Image.asset("assets/challenge_logo.jpeg", scale: 2),
                const SizedBox(height: 40),
                const Text(
                  "BIRIYANI FEST\nVAZHAKKAD\nMARCH 2025",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
