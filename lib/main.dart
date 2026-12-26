import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'demo/demo_backup.dart';
import 'providers/app_provider.dart';
import 'services/backup_parser.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

// Con --dart-define=DEMO_DATA=true el primer arranque carga datos de muestra.
const _demoData = bool.fromEnvironment('DEMO_DATA');

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es', null);
  // shortcut: solo vertical; en horizontal el encabezado fijo deja una tarjeta visible. Soportarlo cuando el encabezado scrollee.
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const BtacoraApp());
}

class BtacoraApp extends StatelessWidget {
  const BtacoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppProvider(),
      child: MaterialApp(
        title: 'B-tácora',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        locale: const Locale('es'),
        supportedLocales: const [Locale('es')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        // Texto del sistema hasta 1.3x: más allá, el encabezado fijo deja la lista sin espacio.
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: child!,
        ),
        home: const _AppRoot(),
      ),
    );
  }
}

class _AppRoot extends StatefulWidget {
  const _AppRoot();

  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> with WidgetsBindingObserver {
  bool _loading = true;
  bool _firstRun = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Refresca la fecha cuando la app vuelve a foreground tras estar en background.
  /// Corrige el caso en que la app queda abierta de un día para el otro.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<AppProvider>().refreshDate();
    }
  }

  Future<void> _init() async {
    final provider = context.read<AppProvider>();
    try {
      await provider.initialize();
    } catch (_) {
      // Notifications or DB error on startup — still proceed to the right screen.
    }
    bool firstRun = false;
    try {
      firstRun = await provider.isFirstRun();
      if (firstRun && _demoData) {
        await provider.importBackup(
          parseBackup(demoBackupJson(provider.today)),
        );
        firstRun = false;
      }
    } catch (_) {}
    if (mounted) {
      setState(() {
        _firstRun = firstRun;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return _firstRun ? const OnboardingScreen() : const HomeScreen();
  }
}
