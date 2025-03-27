import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:weclimbRevive/core/core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:weclimbRevive/presentation/pages/home_page/home_page.dart';
import 'package:weclimbRevive/presentation/pages/gym_search_page/gym_search_page.dart';
import 'package:weclimbRevive/presentation/pages/user_page/user_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase 초기화
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'title',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        scaffoldBackgroundColor: AppColors.systemBackground,
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.systemBackground,
          foregroundColor: Colors.black,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(),
        '/search':
            (context) => const GymSearchPage(searchType: GymSearchType.home),
        '/user': (context) => const UserPage(),
      },
    );
  }
}
