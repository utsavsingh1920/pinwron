import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/pinwron_style.dart';
import 'models/pin_item.dart';
import 'features/splash/splash_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/auth/auth_screen.dart';
import 'features/home/main_shell.dart';

class PinwronApp extends StatefulWidget {
  const PinwronApp({super.key});
  @override
  State<PinwronApp> createState() => PinwronAppState();
}

class PinwronAppState extends State<PinwronApp> {
  bool ready = false;
  bool splashComplete = false;
  bool loggedIn = false;
  bool onboardingDone = false;
  String themePreference = 'system';

  ThemeMode get selectedThemeMode => switch (themePreference) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
  String userName = 'PINWRON Creator';
  String userEmail = '';
  String userBio = 'Discovering and collecting ideas.';
  String? avatarPath;
  String? coverPath;
  final Set<String> saved = {};
  final List<Map<String, dynamic>> created = [];
  final List<String> collections = [];
  final Map<String, List<String>> collectionPins = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await SharedPreferences.getInstance();
    loggedIn = p.getBool('session_active') ?? false;
    onboardingDone = p.getBool('onboarding_done') ?? false;
    themePreference =
        p.getString('theme_preference') ??
        ((p.getBool('dark_mode') ?? false) ? 'dark' : 'light');
    userName = p.getString('user_name') ?? userName;
    userEmail = p.getString('user_email') ?? '';
    userBio = p.getString('user_bio') ?? userBio;
    avatarPath = p.getString('avatar_path');
    coverPath = p.getString('cover_path');
    saved.addAll(p.getStringList('saved_ids') ?? []);
    collections
      ..clear()
      ..addAll(p.getStringList('collections') ?? []);
    final rawCollections = p.getString('collection_pins');
    if (rawCollections != null) {
      try {
        final decoded = jsonDecode(rawCollections) as Map<String, dynamic>;
        collectionPins
          ..clear()
          ..addAll(
            decoded.map(
              (key, value) => MapEntry(key, List<String>.from(value as List)),
            ),
          );
      } catch (_) {
        collectionPins.clear();
      }
    }
    for (final name in collections) {
      collectionPins.putIfAbsent(name, () => <String>[]);
    }
    final raw = p.getString('created_pins');
    if (raw != null) {
      try {
        created.addAll((jsonDecode(raw) as List).cast<Map<String, dynamic>>());
      } catch (_) {}
    }
    if (mounted) setState(() => ready = true);
  }

  Future<void> persist() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('session_active', loggedIn);
    await p.setBool('onboarding_done', onboardingDone);
    await p.setString('theme_preference', themePreference);
    await p.setString('user_name', userName);
    await p.setString('user_email', userEmail);
    await p.setString('user_bio', userBio);
    if (avatarPath != null) {
      await p.setString('avatar_path', avatarPath!);
    } else {
      await p.remove('avatar_path');
    }
    if (coverPath != null) {
      await p.setString('cover_path', coverPath!);
    } else {
      await p.remove('cover_path');
    }
    await p.setStringList('saved_ids', saved.toList());
    await p.setStringList('collections', collections);
    await p.setString('collection_pins', jsonEncode(collectionPins));
    await p.setString('created_pins', jsonEncode(created));
  }

  void login(String name, String email) {
    setState(() {
      userName = name.trim().isEmpty ? email.split('@').first : name.trim();
      userEmail = email.trim();
      loggedIn = true;
      onboardingDone = true;
    });
    persist();
  }

  void setThemePreference(String value) {
    setState(() => themePreference = value);
    persist();
  }

  void logout() {
    setState(() {
      loggedIn = false;
    });
    persist();
  }

  void toggleSave(String id) {
    setState(() {
      if (!saved.add(id)) saved.remove(id);
    });
    persist();
  }

  List<PinItem> get allPins => [
    ...created.map(
      (p) => PinItem(
        p['id'] as String,
        p['title'] as String,
        p['category'] as String,
        p['path'] as String,
        description: p['description'] as String?,
        creator: userName,
      ),
    ),
    ...catalogue,
  ];

  void addPin(Map<String, dynamic> pin) {
    setState(() => created.insert(0, pin));
    persist();
  }

  void createCollection(String name) {
    final value = name.trim();
    if (value.isEmpty || collections.contains(value)) return;
    setState(() {
      collections.insert(0, value);
      collectionPins[value] = <String>[];
    });
    persist();
  }

  void deleteCollection(String name) {
    setState(() {
      collections.remove(name);
      collectionPins.remove(name);
    });
    persist();
  }

  void toggleCollectionPin(String collection, String pinId) {
    if (!collections.contains(collection)) return;
    setState(() {
      final ids = collectionPins.putIfAbsent(collection, () => <String>[]);
      if (!ids.remove(pinId)) ids.add(pinId);
    });
    persist();
  }

  List<PinItem> pinsInCollection(String collection) {
    final ids = collectionPins[collection] ?? const <String>[];
    return allPins.where((pin) => ids.contains(pin.id)).toList();
  }

  void updateProfile(String name, String bio, String? avatar, [String? cover]) {
    setState(() {
      userName = name;
      userBio = bio;
      avatarPath = avatar;
      if (cover != null) coverPath = cover;
    });
    persist();
  }

  @override
  Widget build(BuildContext context) {
    if (!ready) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator(color: brand)),
        ),
      );
    }
    return MaterialApp(
      title: 'PINWRON',
      debugShowCheckedModeBanner: false,
      themeMode: selectedThemeMode,
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF10091B),
        colorScheme: ColorScheme.fromSeed(
          seedColor: brand,
          brightness: Brightness.dark,
          primary: const Color(0xFFB78AFF),
          secondary: const Color(0xFFD6B8FF),
          surface: const Color(0xFF1B1228),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF10091B),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(color: const Color(0xFF1B1228)),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF1B1228),
          indicatorColor: const Color(0xFF3A2454),
          elevation: 8,
          height: 70,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          iconTheme: WidgetStateProperty.resolveWith(
            (states) => IconThemeData(
              color: states.contains(WidgetState.selected)
                  ? const Color(0xFFD8B8FF)
                  : const Color(0xFFB7A9C9),
              size: states.contains(WidgetState.selected) ? 25 : 23,
            ),
          ),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              color: states.contains(WidgetState.selected)
                  ? const Color(0xFFD8B8FF)
                  : const Color(0xFFB7A9C9),
              fontSize: 11,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w800
                  : FontWeight.w600,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF21172F),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: brand,
          primary: brand,
          secondary: brand2,
          surface: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: brand,
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFFDCC5FF),
            disabledForegroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: .2,
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: brand,
            textStyle: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFEDE1FC),
          elevation: 8,
          height: 68,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: brand, size: 25);
            }
            return const IconThemeData(color: muted, size: 23);
          }),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            return TextStyle(
              color: states.contains(WidgetState.selected) ? brand : muted,
              fontSize: 11,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w800
                  : FontWeight.w600,
            );
          }),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: ink,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: canvas,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: brand, width: 1.4),
          ),
        ),
      ),
      home: !splashComplete
          ? SplashIntro(onComplete: () => setState(() => splashComplete = true))
          : loggedIn
          ? MainShell(app: this)
          : (!onboardingDone
                ? OnboardingScreen(
                    onFinish: () {
                      setState(() => onboardingDone = true);
                      persist();
                    },
                  )
                : AuthScreen(onLogin: login)),
    );
  }
}
