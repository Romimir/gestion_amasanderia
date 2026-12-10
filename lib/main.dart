import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'services/background_sync_service.dart';
import 'themes/app_theme.dart';
import 'viewmodel/auth_viewmodel.dart';
import 'viewmodel/locale_viewmodel.dart';
import 'viewmodel/order_viewmodel.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Supabase.initialize(
    url: dotenv.env['Supabase_URL']!,
    publishableKey: dotenv.env['Supabase_Publishable_Key']!,
  );

  BackgroundSyncService.inicializar();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleViewModel()),
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(
          create: (_) => OrderViewModel()
            ..iniciarSincronizacionAutomatica(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  StreamSubscription<NotificacionSync>? _syncSub;
  OverlayEntry? _bannerActual;
  Timer? _timerBanner;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncSub = context.read<OrderViewModel>().eventosSync.listen((evento) {
        Color colorFondo = Colors.black;
        IconData icono = Icons.sync;

        if (evento.tipo == TipoNotificacionSync.advertencia) {
          colorFondo = Colors.orange.shade900;
          icono = Icons.cloud_off;
        } else if (evento.tipo == TipoNotificacionSync.exito) {
          colorFondo = Colors.black;
          icono = Icons.cloud_done;
        }

        _mostrarBannerSuperior(evento.mensaje, colorFondo, icono);
      });
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      final orderVM = context.read<OrderViewModel>();
      orderVM.reconectarTiempoReal();
      orderVM.cargarPedidos(silencioso: true);
    }
  }

  void _mostrarBannerSuperior(String mensaje, Color colorFondo, IconData icono) {
    final overlay = rootNavigatorKey.currentState?.overlay;
    if (overlay == null) return;

    _timerBanner?.cancel();
    if (_bannerActual?.mounted ?? false) {
      _bannerActual!.remove();
    }
    _bannerActual = null;

    final contextOverlay = overlay.context;
    final topPadding =
        MediaQuery.of(contextOverlay).padding.top + kToolbarHeight + 10;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Positioned(
        top: topPadding,
        left: 16,
        right: 16,
        child: Material(
          color: colorFondo,
          elevation: 6,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icono, color: Colors.white, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    mensaje,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    _bannerActual = entry;
    overlay.insert(entry);

    _timerBanner = Timer(const Duration(seconds: 4), () {
      if (entry.mounted) {
        entry.remove();
      }
      if (_bannerActual == entry) {
        _bannerActual = null;
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timerBanner?.cancel();
    if (_bannerActual?.mounted ?? false) {
      _bannerActual!.remove();
    }
    _syncSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localeVM = context.watch<LocaleViewModel>();

    return MaterialApp(
      navigatorKey: rootNavigatorKey,
      title: 'Gestión Amasandería',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: localeVM.locale,
      supportedLocales: const [
        Locale('es'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  String? _ultimaSesionId;

  @override
  Widget build(BuildContext context) {
    final authViewModel = context.read<AuthViewModel>();

    return StreamBuilder(
      stream: authViewModel.authStateChanges,
      builder: (context, snapshot) {
        final session = Supabase.instance.client.auth.currentSession;
        if (session != null) {
          if (_ultimaSesionId != session.user.id) {
            _ultimaSesionId = session.user.id;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                context.read<OrderViewModel>().cargarPedidos();
              }
            });
          }
          return const DashboardScreen();
        }
        _ultimaSesionId = null;
        return const LoginScreen();
      },
    );
  }
}