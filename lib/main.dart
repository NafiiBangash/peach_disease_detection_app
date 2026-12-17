import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:peach_detect/pages/loginpage.dart';
import 'package:peach_detect/pages/medicine_page.dart';
import 'package:peach_detect/pages/singup.dart';
import 'package:peach_detect/pages/symptoms_page.dart';
import 'package:peach_detect/pages/treatment_page.dart';
import 'package:peach_detect/splash_screen.dart';
import 'core/ml/model_service.dart';
import 'pages/dashboard_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final modelService = ModelService();
  await modelService.init(); // Check Debug Console for Input/Output shapes
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PEACH DISEASE DETECTION',
      theme: ThemeData(
        primarySwatch: Colors.blue,

      ),
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const Loginpage(),
        '/signup': (context) => const Signup(),
        '/dashboard': (context) => const DashboardScreen(),
        '/symptoms': (context) => const SymptomsPage(),
        '/treatment': (context) => const TreatmentPage(),
        '/medicine': (context) => const MedicinePage(),
      },
    );
  }
}
