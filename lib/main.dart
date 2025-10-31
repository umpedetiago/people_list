import 'package:flutter/material.dart';

import 'core/di/service_locator.dart';
import 'features/home/view/home_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  configureDependencies();
  runApp(const PeopleListApp());
}

class PeopleListApp extends StatelessWidget {
  const PeopleListApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'People List',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomeView(),
      debugShowCheckedModeBanner: false,
    );
  }
}
