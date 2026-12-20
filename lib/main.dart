import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const ShopsApp());
}

class ShopsApp extends StatelessWidget {
  const ShopsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'دليل المحلات',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      // التطبيق كله بالعربي، فبنخلي اتجاه الشاشة من اليمين للشمال
      builder: (BuildContext context, Widget? child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox(),
        );
      },
      home: const HomeScreen(),
    );
  }
}
