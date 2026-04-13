import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/aa.dart';
import 'package:flutter_application_1/pages/dashboard.dart';
import 'package:flutter_application_1/widgets/ex3_container.dart';

// http://130.94.22.119:8000/api/login
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Simple Login',
      debugShowCheckedModeBanner: false,
      home: Ex3Container(),
    );
  }
}

//happy hour sales , special promotion , new arrival , hot item