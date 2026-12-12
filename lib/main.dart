import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/course_provider.dart';
import 'providers/notice_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/routine_provider.dart';
import 'providers/task_provider.dart';
import 'screens/main_shell.dart';
import 'screens/profile_form_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(CampusMateApp(storage: StorageService(prefs)));
}

class CampusMateApp extends StatelessWidget {
  final StorageService storage;

  const CampusMateApp({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProfileProvider(storage)),
        ChangeNotifierProvider(create: (_) => CourseProvider(storage)),
        ChangeNotifierProvider(create: (_) => TaskProvider(storage)),
        ChangeNotifierProvider(create: (_) => RoutineProvider(storage)),
        ChangeNotifierProvider(create: (_) => NoticeProvider(storage)),
      ],
      child: MaterialApp(
        title: 'CampusMate',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _RootGate(),
      ),
    );
  }
}

/// Shows the profile setup form on first launch, then the main app.
class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final isSetup = context.watch<ProfileProvider>().isSetup;
    return isSetup
        ? const MainShell()
        : const ProfileFormScreen(isSetup: true);
  }
}
