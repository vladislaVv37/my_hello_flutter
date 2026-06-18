import 'package:flutter/material.dart';
import 'screens/task_list_screen.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final isDark = await StorageService.loadTheme();
  final city = await StorageService.loadCity();
  runApp(MyApp(isDarkTheme: isDark, initialCity: city));
}

class MyApp extends StatefulWidget {
  final bool isDarkTheme;
  final String initialCity;

  const MyApp({super.key, required this.isDarkTheme, required this.initialCity});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool _isDarkTheme;

  @override
  void initState() {
    super.initState();
    _isDarkTheme = widget.isDarkTheme;
  }

  void _toggleTheme(bool isDark) {
    setState(() {
      _isDarkTheme = isDark;
    });
    StorageService.saveTheme(isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'To-Do App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: _isDarkTheme ? ThemeMode.dark : ThemeMode.light,
      home: TaskListScreen(
        isDarkTheme: _isDarkTheme,
        onThemeChanged: _toggleTheme,
        initialCity: widget.initialCity,
      ),
    );
  }
}
