import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as fa;
import 'theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/medicine_provider.dart';
import 'navigation/app_router.dart';
import 'data/models/user.dart';
import 'data/models/medicine.dart';
import 'data/models/health_record.dart';
import 'services/alarm_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase FIRST
  await Firebase.initializeApp();
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register ALL adapters BEFORE opening any boxes
  Hive.registerAdapter(MedicineModelAdapter());
  Hive.registerAdapter(MedicineFrequencyAdapter());
  Hive.registerAdapter(UserAdapter());
  Hive.registerAdapter(HealthRecordAdapter());
  
  // Open boxes AFTER registering adapters
  await Hive.openBox<User>('users');
  await Hive.openBox<MedicineModel>('medicines');
  await Hive.openBox<HealthRecord>('health_records');
  
  // Initialize alarm service and check permissions
  await AlarmService.initialize();
  
  runApp(const CareTrackApp());
}

class CareTrackApp extends StatelessWidget {
  const CareTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => MedicineProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp.router(
            title: 'CareTrack+',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            routerConfig: AppRouter.router(context),
          );
        },
      ),
    );
  }
}
