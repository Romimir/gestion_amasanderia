import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:workmanager/workmanager.dart';
import '../database/database_helper.dart';
import 'supabase_order_service.dart';

const String tareaSyncPeriodica = 'sync_pedidos_periodica';
const String tareaSyncUnica = 'sync_pedidos_unica';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();

    try {
      await dotenv.load(fileName: '.env');
      final supabaseUrl = dotenv.env['Supabase_URL'] ?? '';
      final supabasePublishableKey =
          dotenv.env['Supabase_Publishable_Key'] ?? '';

      if (supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) {
        return false;
      }

      try {
        Supabase.instance.client;
      } catch (_) {
        await Supabase.initialize(
          url: supabaseUrl,
          publishableKey: supabasePublishableKey,
          authOptions: const FlutterAuthClientOptions(
            autoRefreshToken: false,
          ),
        );
      }

      final sincronizados =
          await BackgroundSyncService.sincronizarColaPendiente();

      if (sincronizados > 0) {
        await BackgroundSyncService.mostrarNotificacionSistema(
          titulo: 'Sincronización completada',
          cuerpo: sincronizados == 1
              ? '1 pedido pendiente se subió automáticamente a la nube.'
              : '$sincronizados pedidos pendientes se subieron automáticamente a la nube.',
        );
      }

      return true;
    } catch (e) {
      debugPrint('Error en BackgroundSyncService ($task): $e');
      return false;
    }
  });
}

class BackgroundSyncService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static bool _notificacionesInicializadas = false;
  static bool _enEjecucion = false;

  /// Se llama desde main.dart cuando la app abre con interfaz visual
  static Future<void> inicializar() async {
    await _inicializarPluginNotificaciones();

    final androidImplementation =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidImplementation?.requestNotificationsPermission();

    await Workmanager().initialize(callbackDispatcher);

    await Workmanager().registerPeriodicTask(
      'amasanderia_sync_periodico_id',
      tareaSyncPeriodica,
      frequency: const Duration(minutes: 15),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
  }

  static Future<void> programarSincronizacionUnica() async {
    await Workmanager().registerOneOffTask(
      'amasanderia_sync_inmediato_id',
      tareaSyncUnica,
      existingWorkPolicy: ExistingWorkPolicy.replace,
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
  }

  /// Seguro para ejecutarse tanto en foreground como en background isolate
  static Future<void> _inicializarPluginNotificaciones() async {
    if (_notificacionesInicializadas) return;

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _notificationsPlugin.initialize(settings: initSettings);
    _notificacionesInicializadas = true;
  }

  static Future<void> mostrarNotificacionSistema({
    required String titulo,
    required String cuerpo,
    int id = 1001,
  }) async {
    await _inicializarPluginNotificaciones();

    const androidDetails = AndroidNotificationDetails(
      'amasanderia_sync_channel',
      'Sincronización y Pedidos',
      channelDescription:
          'Notificaciones de sincronización en segundo plano y nuevos pedidos',
      importance: Importance.high,
      priority: Priority.high,
    );

    const details = NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(
      id: id,
      title: titulo,
      body: cuerpo,
      notificationDetails: details,
    );
  }

  static Future<int> sincronizarColaPendiente({
    void Function(int? id)? onIdSincronizado,
  }) async {
    if (_enEjecucion) return 0;
    _enEjecucion = true;

    final db = DatabaseHelper.instance;
    final supabaseService = SupabaseOrderService();
    int subidos = 0;

    try {
      final pendientesCrear = await db.reclamarPedidosPendientesCrear();
      for (final pedidoLocal in pendientesCrear) {
        final localId = pedidoLocal.id;
        try {
          final creadoNube = await supabaseService
              .insertarPedido(pedidoLocal)
              .timeout(const Duration(seconds: 8));

          onIdSincronizado?.call(creadoNube.id);
          if (localId != null) {
            await db.marcarComoSincronizado(localId, nuevoIdNube: creadoNube.id);
          }
          subidos++;
        } catch (_) {
          if (localId != null) {
            await db.revertirEstadoSubiendo(localId);
          }
        }
      }

      final pendientesActualizar = await db.getPedidosPendientesActualizar();
      for (final pedidoEditado in pendientesActualizar) {
        try {
          final id = pedidoEditado.id;
          if (id == null) continue;
          onIdSincronizado?.call(id);
          await supabaseService
              .actualizarPedido(pedidoEditado)
              .timeout(const Duration(seconds: 8));
          await db.marcarComoSincronizado(id);
          subidos++;
        } catch (_) {}
      }

      final pendientesEliminar = await db.getIdsPendientesEliminar();
      for (final idEliminar in pendientesEliminar) {
        try {
          onIdSincronizado?.call(idEliminar);
          await supabaseService
              .eliminarPedido(idEliminar)
              .timeout(const Duration(seconds: 8));
          await db.eliminarDeColaEliminados(idEliminar);
          subidos++;
        } catch (_) {}
      }
    } finally {
      _enEjecucion = false;
    }

    return subidos;
  }
}