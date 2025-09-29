import 'package:flutter/material.dart';
import 'package:shore_bird_app_testing/version_manager.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Internal Shorebird Demo',
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final InternalUpdater _updater;

  @override
  void initState() {
    super.initState();
    // _updater = InternalUpdater(
    //   versionJsonUrl: 'https://yourserver.com/version.json',
    // );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updater.checkForPatch(context);
      _updater.checkForHardUpdate(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Internal App Updates')),
      body: Center(child: const Text('App is running!')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _updater.checkForPatch(context),
        child: const Icon(Icons.refresh),
      ),
    );
  }
}
