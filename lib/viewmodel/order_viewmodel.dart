import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../database/database_helper.dart';
import '../models/order_model.dart';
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

  // Cola en memoria de pedidos creados/modificados sin conexión
  final List<Order> _pendientesCrear = [];
  final List<Order> _pendientesActualizar = [];
  final List<int> _pendientesEliminar = [];

  // IDs modificados recientemente por ESTE dispositivo para no confundirlos con cambios externos
  final Set<int> _idsPropiosRecientes = {};

  RealtimeChannel? _canalRealtime;
  Timer? _timerConexion;
  bool _sincronizandoCola = false;

  final StreamController<NotificacionSync> _eventosSyncController =
      StreamController<NotificacionSync>.broadcast();

  List<Order> get pedidos => _pedidos;
  bool get isLoading => _isLoading;
  bool get tieneInternet => _tieneInternet;
  int get cantidadPendientes =>
      _pendientesCrear.length +
      _pendientesActualizar.length +
      _pendientesEliminar.length;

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
      final conectadoAhora = await _verificarConexionReal();

      if (!conectadoAhora && _tieneInternet) {
        _tieneInternet = false;
        notifyListeners();
        _emitirAviso(
          'Sin conexión a internet. Los cambios se guardarán en el dispositivo.',
          TipoNotificacionSync.advertencia,
        );
      } else if (conectadoAhora && !_tieneInternet) {
        _tieneInternet = true;
        notifyListeners();
        await _procesarColaPendiente();
      } else if (conectadoAhora && cantidadPendientes > 0) {
        await _procesarColaPendiente();
      }
    });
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
            if (cantidadPendientes > 0) {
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

            // Solo notifica cambios si se realizo llego un cambio desde otro dispositivo a supabase
            if (esCambioPropio) return;

            String mensaje = 'Pedidos sincronizados con la nube';
            if (payload.eventType == PostgresChangeEvent.insert) {
              final cliente = payload.newRecord['cliente'] ?? '';
              mensaje =
                  'Nuevo pedido agendado ${cliente.toString().isNotEmpty ? ': $cliente' : ''}';
            } else if (payload.eventType == PostgresChangeEvent.update) {
              final cliente = payload.newRecord['cliente'] ?? '';
              final estado = payload.newRecord['estadoEntrega'] ?? '';
              mensaje =
                  'El pedido de ${cliente.toString().isNotEmpty ? ' $cliente se encuentra': ''}$estado';
            } else if (payload.eventType == PostgresChangeEvent.delete) {
              final cliente = payload.oldRecord['cliente'] ?? '';
              mensaje = 'El pedido de $cliente fue eliminado desde otro dispositivo';
            }

            _emitirAviso(mensaje, TipoNotificacionSync.info);
          },
        )
        .subscribe();
  }

  Future<void> _procesarColaPendiente() async {
    if (_sincronizandoCola || cantidadPendientes == 0) return;
    _sincronizandoCola = true;

    int subidos = 0;

    try {
      final crearCopia = List<Order>.from(_pendientesCrear);
      for (final pedidoLocal in crearCopia) {
        try {
          final creadoNube = await _supabaseService
              .insertarPedido(pedidoLocal)
              .timeout(const Duration(seconds: 8));
          _marcarIdPropio(creadoNube.id);
          _pendientesCrear.remove(pedidoLocal);
          subidos++;
        } catch (_) {}
      }

      final actualizarCopia = List<Order>.from(_pendientesActualizar);
      for (final pedidoEditado in actualizarCopia) {
        try {
          _marcarIdPropio(pedidoEditado.id);
          await _supabaseService
              .actualizarPedido(pedidoEditado)
              .timeout(const Duration(seconds: 8));
          _pendientesActualizar.remove(pedidoEditado);
          subidos++;
        } catch (_) {}
      }

      final eliminarCopia = List<int>.from(_pendientesEliminar);
      for (final idEliminar in eliminarCopia) {
        try {
          _marcarIdPropio(idEliminar);
          await _supabaseService
              .eliminarPedido(idEliminar)
              .timeout(const Duration(seconds: 8));
          _pendientesEliminar.remove(idEliminar);
          subidos++;
        } catch (_) {}
      }

      if (subidos > 0) {
        await cargarPedidos(silencioso: true);
        _emitirAviso(
          subidos == 1
              ? 'Conexión restablecida: 1 pedido pendiente se subió a la nube.'
              : 'Conexión restablecida: $subidos pedidos pendientes se subieron a la nube.',
          TipoNotificacionSync.exito,
        );
      }
    } finally {
      _sincronizandoCola = false;
      notifyListeners();
    }
  }

  Future<void> cargarPedidos({bool silencioso = false}) async {
    if (!silencioso) {
      _isLoading = true;
      notifyListeners();
    }

    try {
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
      await DatabaseHelper.instance.insertPedido(pedidoCreado);
      _pedidos = await DatabaseHelper.instance.getPedidos();
      notifyListeners();

      _emitirAviso(
        'Se creó un nuevo pedido (${pedidoCreado.cliente}) y se subió a la nube.',
        TipoNotificacionSync.exito,
      );
    } catch (e) {
      debugPrint('Sin internet al crear pedido, encolando localmente: $e');
      _tieneInternet = false;
      final localId = await DatabaseHelper.instance.insertPedido(pedido);
      _pendientesCrear.add(pedido.copyWith(id: localId));
      _pedidos = await DatabaseHelper.instance.getPedidos();
      notifyListeners();

      _emitirAviso(
        'Sin internet: el pedido se guardó en el teléfono y se subirá al reconectar.',
        TipoNotificacionSync.advertencia,
      );
    }
  }

  Future<void> actualizarPedido(Order pedido) async {
    await DatabaseHelper.instance.updatePedido(pedido);
    _pedidos = await DatabaseHelper.instance.getPedidos();
    notifyListeners();

    try {
      _marcarIdPropio(pedido.id);
      await _supabaseService
          .actualizarPedido(pedido)
          .timeout(const Duration(seconds: 8));
      _tieneInternet = true;

      _emitirAviso(
        'Pedido actualizado y sincronizado con la nube.',
        TipoNotificacionSync.exito,
      );
    } catch (e) {
      debugPrint('Sin red al actualizar pedido, encolando: $e');
      _tieneInternet = false;
      _pendientesActualizar.removeWhere((p) => p.id == pedido.id);
      _pendientesActualizar.add(pedido);
      notifyListeners();

      _emitirAviso(
        'Sin internet: cambios guardados localmente. Se subirán al recuperar conexión.',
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
    );
    _pedidos = await DatabaseHelper.instance.getPedidos();
    notifyListeners();

    try {
      _marcarIdPropio(id);
      await _supabaseService
          .actualizarEstadoEntrega(id, nuevoEstado, editadoPor: editadoPor)
          .timeout(const Duration(seconds: 8));
      _tieneInternet = true;

      _emitirAviso(
        'Estado actualizado a "$nuevoEstado" en la nube.',
        TipoNotificacionSync.exito,
      );
    } catch (e) {
      debugPrint('Sin red al cambiar estado, encolando: $e');
      _tieneInternet = false;
      final pedidoActualizado = _pedidos.firstWhere((p) => p.id == id);
      _pendientesActualizar.removeWhere((p) => p.id == id);
      _pendientesActualizar.add(pedidoActualizado);
      notifyListeners();

      _emitirAviso(
        'Sin internet: estado actualizado en el teléfono. Pendiente de subir.',
        TipoNotificacionSync.advertencia,
      );
    }
  }

  Future<void> eliminarPedido(int id) async {
    await DatabaseHelper.instance.deletePedido(id);
    _pedidos = await DatabaseHelper.instance.getPedidos();
    notifyListeners();

    try {
      _marcarIdPropio(id);
      await _supabaseService
          .eliminarPedido(id)
          .timeout(const Duration(seconds: 8));
      _tieneInternet = true;

      _emitirAviso(
        'Pedido eliminado de la nube.',
        TipoNotificacionSync.exito,
      );
    } catch (e) {
      debugPrint('Sin red al eliminar pedido, encolando: $e');
      _tieneInternet = false;
      _pendientesEliminar.add(id);
      notifyListeners();

      _emitirAviso(
        'Sin internet: pedido eliminado localmente. Se sincronizará al volver la señal.',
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