import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'data/local/hive_triage_local_data_source.dart';
import 'presentation/providers/app_providers.dart';
import 'presentation/screens/triage_form_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final localDataSource = await HiveTriageLocalDataSource.create();

  runApp(
    ProviderScope(
      overrides: [
        triageLocalDataSourceProvider.overrideWithValue(localDataSource),
      ],
      child: const ParamedicTriageApp(),
    ),
  );
}

class ParamedicTriageApp extends ConsumerStatefulWidget {
  const ParamedicTriageApp({super.key});

  @override
  ConsumerState<ParamedicTriageApp> createState() => _ParamedicTriageAppState();
}

class _ParamedicTriageAppState extends ConsumerState<ParamedicTriageApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(syncServiceProvider).start();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(syncServiceProvider).onAppResumed();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Paramedic Triage Intake',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const TriageFormScreen(),
    );
  }
}
