// shortcut: Flutter 3.50 deprecates this import for package:material_ui,
// which Flutter 3.32 (the minimum) lacks; switch when the minimum ships it.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

void main() => runApp(const ExampleApp());

/// The example app. It shows a placeholder until the package has an API to
/// demonstrate.
class ExampleApp extends StatelessWidget {
  /// Creates the example app.
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'brand_design_system example',
      home: Scaffold(
        body: Center(
          child: Text('brand_design_system: the brand catalog comes next.'),
        ),
      ),
    );
  }
}
