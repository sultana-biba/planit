import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/task_list_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/availability_screen.dart';
import 'screens/meeting_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
      title: 'PlanIt',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      initialRoute: '/',
      routes: {
        '/':        (_) => const SplashScreen(),
        '/auth':    (_) => const AuthScreen(),
        '/tasks':   (_) =>  TaskListScreen(),
        '/availability': (context) => AvailabilityScreen(),
        '/schedule-meeting': (context) => ScheduleMeetingScreen(),
      },
     // home: SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PlanIt Home'),
      ),
      body: const Center(
        child: Text('Firebase initialized successfully!'),
      ),
    );
  }
}

