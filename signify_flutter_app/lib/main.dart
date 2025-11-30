
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:signify_flutter_app/ui/home/home_screen.dart';

void main() async {
  // Ensure that plugin services are initialized so that `availableCameras()`
  // can be called before `runApp()`
  WidgetsFlutterBinding.ensureInitialized();

  // Request camera permission
  await Permission.camera.request();
  
  runApp(const SignifyApp());
}

class SignifyApp extends StatelessWidget {
  const SignifyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Signify',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
