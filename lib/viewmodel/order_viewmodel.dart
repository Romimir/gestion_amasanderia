import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../database/database_helper.dart';
import '../models/order_model.dart';
import '../services/background_sync_service.dart';
import '../services/supabase_order_service.dart';

enum TipoNotificacionSync { info, exito, advertencia }

class NotificacionSync {
  final String mensaje;
  final TipoNotificacionSync tipo;

  NotificacionSync(this.mensaje, this.tipo);
}

class OrderViewModel extends ChangeNotifier {
  final SupabaseOrderService _supabaseService = SupabaseOrderService();

  List<Order> _pedidos = [];
  bool _isLoading = false;
  bool _tieneInternet = true;
  int _cantidadPendientes = 0;

  // IDs modificados recientemente por ESTE dispositivo para no confundirlos con cambios externos
  final Set<int> _idsPropiosRecientes = {};

  RealtimeChannel? _canalRealtime;
  Timer? _timerConexion;
  bool _sincronizandoCola = false;
  bool _cargandoPedidos = false;

  final StreamController<NotificacionSync> _eventosSyncController =
      StreamController<NotificacionSync>.broadcast();

  List<Order> get pedidos => _pedidos;
  bool get isLoading => _isLoading;
  bool get tieneInternet => _tieneInternet;
  int get cantidadPendientes => _cantidadPendientes;

  Stream<NotificacionSync> get eventosSync => _eventosSyncController.stream;

  void _emitirAviso(String mensaje, TipoNotificacionSync tipo) {
    if (!_eventosSyncController.isClosed) {
      _eventosSyncController.add(NotificacionSync(mensaje, tipo));
    }
  }

  void _marcarIdPropio(int? id) {
    if (id == null) return;
    _idsPropiosRecientes.add(id);
    Future.delayed(const Duration(seconds: 6), () {
      _idsPropiosRecientes.remove(id);
    });
  }

  Future<void> _actualizarContadorPendientes() async {
    _cantidadPendientes = await DatabaseHelper.instance.contarPendientesSync();
  }

  Future<bool> _verificarConexionReal() async {
    try {
      final result = await InternetAddress.lookup('supabase.co')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  void iniciarSincronizacionAutomatica() {
    _iniciarEscuchaTiempoReal();

    _timerConexion?.cancel();
    _timerConexion = Timer.periodic(const Duration(seconds: 6), (_) async {
      await _actualizarContadorPendientes();
      final conectadoAhora = await _verificarConexionReal();

      if (!conectadoAhora && _tieneInternet) {
        _tieneInternet = false;
        notifyListeners();
        _emitirAviso(
          'Sin internet. Los pedidos se guardarán en el teléfono hasta que vuelva la señal.',
          TipoNotificacionSync.advertencia,
        );
      } else if (conectadoAhora && !_tieneInternet) {
        _tieneInternet = true;
        notifyListeners();
        await _procesarColaPendiente();
      } else if (conectadoAhora && _cantidadPendientes > 0) {
        await _procesarColaPendiente();
      }
    });
  }

  Future<void> reconectarTiempoReal() async {
    await _canalRealtime?.unsubscribe();
    _canalRealtime = null;
    _iniciarEscuchaTiempoReal();
  }

  void _iniciarEscuchaTiempoReal() {
    if (_canalRealtime != null) return;

    _canalRealtime = Supabase.instance.client
        .channel('public:pedidos')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'pedidos',
          callback: (payload) async {
            await _actualizarContadorPendientes();
            if (_cantidadPendientes > 0) {
              await _procesarColaPendiente();
              return;
            }

            // Obtener ID del pedido que se modificó y verificar si fue modificado por este dispositivo
            final dynamic rawId =
                payload.newRecord['id'] ?? payload.oldRecord['id'];
            final int? idEvento = rawId is int
                ? rawId
                : int.tryParse(rawId?.toString() ?? '');
            final bool esCambioPropio =
                idEvento != null && _idsPropiosRecientes.contains(idEvento);

            await cargarPedidos(silencioso: true);

            // Solo notifica cambios si llegó un cambio desde otro dispositivo a Supabase
            if (esCambioPropio) return;

            String mensaje = 'Pedidos actualizados';
            if (payload.eventType == PostgresChangeEvent.insert) {
              final cliente = payload.newRecord['cliente'];
              mensaje = 'Se agendó un pedido para $cliente';

              // Notificación real del sistema
              await BackgroundSyncService.mostrarNotificacionSistema(
                titulo: 'Nuevo pedido en Amasandería',
                cuerpo: mensaje,
                id: idEvento ?? 2001,
              );
            } else if (payload.eventType == PostgresChangeEvent.update) {
              final cliente = payload.newRecord['cliente'];
              final estado = payload.newRecord['estadoEntrega'];
              mensaje = 'El pedido de $cliente se encuentra "$estado"';
            } else if (payload.eventType == PostgresChangeEvent.delete) {
              final cliente = payload.oldRecord['cliente'];
              mensaje = 'Se eliminó el pedido de $cliente desde otro dispositivo';
            }

            _emitirAviso(mensaje, TipoNotificacionSync.info);
          },
        )
        .subscribe();
  }

  Future<void> _procesarColaPendiente() async {
    await _actualizarContadorPendientes();
    if (_sincronizandoCola || _cantidadPendientes == 0) return;
    _sincronizandoCola = true;

    try {
      final subidos = await BackgroundSyncService.sincronizarColaPendiente(
        onIdSincronizado: _marcarIdPropio,
      );

      await _actualizarContadorPendientes();

      if (subidos > 0) {
        await cargarPedidos(silencioso: true);
        final textoAviso = subidos == 1
            ? 'Conexión restaurada: se subió 1 pedido pendiente.'
            : 'Conexión restaurada: se subieron $subidos pedidos pendientes.';

        _emitirAviso(textoAviso, TipoNotificacionSync.exito);
        await BackgroundSyncService.mostrarNotificacionSistema(
          titulo: 'Pedidos sincronizados',
          cuerpo: textoAviso,
        );
      }
    } finally {
      _sincronizandoCola = false;
      notifyListeners();
    }
  }

  Future<void> cargarPedidos({bool silencioso = false}) async {
    if (_cargandoPedidos) return;
    _cargandoPedidos = true;

    if (!silencioso) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      await _procesarColaPendiente();

      final pedidosNube = await _supabaseService
          .obtenerPedidos()
          .timeout(const Duration(seconds: 8));

      _tieneInternet = true;
      await DatabaseHelper.instance.sincronizarDesdeNube(pedidosNube);
      _pedidos = await DatabaseHelper.instance.getPedidos();
    } catch (e) {
      debugPrint('Cargando respaldo local SQLite: $e');
      _tieneInternet = await _verificarConexionReal();
      _pedidos = await DatabaseHelper.instance.getPedidos();
    } finally {
      _cargandoPedidos = false;
      await _actualizarContadorPendientes();
      if (!silencioso) {
        _isLoading = false;
      }
      notifyListeners();
    }
  }

  Future<void> agregarPedido(Order pedido) async {
    try {
      final pedidoCreado = await _supabaseService
          .insertarPedido(pedido)
          .timeout(const Duration(seconds: 8));

      _marcarIdPropio(pedidoCreado.id);
      _tieneInternet = true;
      await DatabaseHelper.instance.insertPedido(
        pedidoCreado,
        estadoSync: 'sincronizado',
      );
      _pedidos = await DatabaseHelper.instance.getPedidos();
      await _actualizarContadorPendientes();
      notifyListeners();

      _emitirAviso(
        'Pedido de ${pedidoCreado.cliente} guardado y subido.',
        TipoNotificacionSync.exito,
      );
    } catch (e) {
      debugPrint('Sin internet al crear pedido, guardando en SQLite: $e');
      _tieneInternet = false;
      await DatabaseHelper.instance.insertPedido(
        pedido,
        estadoSync: 'pendiente_crear',
      );
      await BackgroundSyncService.programarSincronizacionUnica();
      _pedidos = await DatabaseHelper.instance.getPedidos();
      await _actualizarContadorPendientes();
      notifyListeners();

      _emitirAviso(
        'Sin internet: pedido guardado en el teléfono ($_cantidadPendientes pendiente${_cantidadPendientes == 1 ? '' : 's'} por subir).',
        TipoNotificacionSync.advertencia,
      );
    }
  }

  Future<void> actualizarPedido(Order pedido) async {
    await DatabaseHelper.instance.updatePedido(
      pedido,
      estadoSync: 'pendiente_actualizar',
    );
    _pedidos = await DatabaseHelper.instance.getPedidos();
    await _actualizarContadorPendientes();
    notifyListeners();

    try {
      _marcarIdPropio(pedido.id);
      await _supabaseService
          .actualizarPedido(pedido)
          .timeout(const Duration(seconds: 8));
      if (pedido.id != null) {
        await DatabaseHelper.instance.marcarComoSincronizado(pedido.id!);
      }
      _tieneInternet = true;
      await _actualizarContadorPendientes();
      notifyListeners();

      _emitirAviso(
        'Cambios del pedido guardados y sincronizados.',
        TipoNotificacionSync.exito,
      );
    } catch (e) {
      debugPrint('Sin internet al actualizar pedido, guardando en SQLite: $e');
      _tieneInternet = false;
      await BackgroundSyncService.programarSincronizacionUnica();
      notifyListeners();

      _emitirAviso(
        'Sin internet: cambios guardados en el teléfono ($_cantidadPendientes pendiente${_cantidadPendientes == 1 ? '' : 's'} por subir).',
        TipoNotificacionSync.advertencia,
      );
    }
  }

  Future<void> actualizarEstadosPedido(
    int id, {
    required String estadoPago,
    required String estadoEntrega,
    String? editadoPor,
  }) async {
    final index = _pedidos.indexWhere((p) => p.id == id);
    if (index == -1) return;

    final pedidoActualizado = _pedidos[index].copyWith(
      estadoPago: estadoPago,
      estadoEntrega: estadoEntrega,
      editadoPor: editadoPor ?? _pedidos[index].editadoPor,
    );

    await actualizarPedido(pedidoActualizado);
  }

  Future<void> actualizarEstado(
    int id,
    String nuevoEstado, {
    String? editadoPor,
  }) async {
    await DatabaseHelper.instance.updateEstadoEntrega(
      id,
      nuevoEstado,
      editadoPor: editadoPor,
      estadoSync: 'pendiente_actualizar',
    );
    _pedidos = await DatabaseHelper.instance.getPedidos();
    await _actualizarContadorPendientes();
    notifyListeners();

    try {
      _marcarIdPropio(id);
      await _supabaseService
          .actualizarEstadoEntrega(id, nuevoEstado, editadoPor: editadoPor)
          .timeout(const Duration(seconds: 8));
      await DatabaseHelper.instance.marcarComoSincronizado(id);
      _tieneInternet = true;
      await _actualizarContadorPendientes();
      notifyListeners();

      _emitirAviso(
        'Estado actualizado a "$nuevoEstado".',
        TipoNotificacionSync.exito,
      );
    } catch (e) {
      debugPrint('Sin internet al cambiar estado, guardando en SQLite: $e');
      _tieneInternet = false;
      await BackgroundSyncService.programarSincronizacionUnica();
      notifyListeners();

      _emitirAviso(
        'Sin internet: estado guardado en el teléfono ($_cantidadPendientes pendiente${_cantidadPendientes == 1 ? '' : 's'} por subir).',
        TipoNotificacionSync.advertencia,
      );
    }
  }

  Future<void> eliminarPedido(int id) async {
    await DatabaseHelper.instance.encolarEliminacion(id);
    _pedidos = await DatabaseHelper.instance.getPedidos();
    await _actualizarContadorPendientes();
    notifyListeners();

    try {
      _marcarIdPropio(id);
      await _supabaseService
          .eliminarPedido(id)
          .timeout(const Duration(seconds: 8));
      await DatabaseHelper.instance.eliminarDeColaEliminados(id);
      _tieneInternet = true;
      await _actualizarContadorPendientes();
      notifyListeners();

      _emitirAviso(
        'Pedido eliminado.',
        TipoNotificacionSync.exito,
      );
    } catch (e) {
      debugPrint('Sin internet al eliminar pedido, guardando en SQLite: $e');
      _tieneInternet = false;
      await BackgroundSyncService.programarSincronizacionUnica();
      notifyListeners();

      _emitirAviso(
        'Sin internet: pedido eliminado en el teléfono ($_cantidadPendientes cambio${_cantidadPendientes == 1 ? '' : 's'} pendiente${_cantidadPendientes == 1 ? '' : 's'} por subir).',
        TipoNotificacionSync.advertencia,
      );
    }
  }

  @override
  void dispose() {
    _timerConexion?.cancel();
    _canalRealtime?.unsubscribe();
    _eventosSyncController.close();
    super.dispose();
  }
}