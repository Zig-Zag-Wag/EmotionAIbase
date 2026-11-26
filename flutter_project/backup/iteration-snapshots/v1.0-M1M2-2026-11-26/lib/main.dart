import 'package:flutter/material.dart';
import 'package:foundation/foundation.dart';

void main() => runApp(const ReferenceApp());

/// Minimal runnable shell; pages, router and theme arrive in later modules.
class ReferenceApp extends StatelessWidget {
  const ReferenceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Foundation Reference')),
        body: Center(
          child: Text('Foundation ready: ${SessionMode.demo.name} mode.'),
        ),
      ),
    );
  }
}
