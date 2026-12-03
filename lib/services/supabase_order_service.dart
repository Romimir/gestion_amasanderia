import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order_model.dart';

class SupabaseOrderService {
  final SupabaseClient _client = Supabase.instance.client;
  static const String _tabla = 'pedidos';

  Future<List<Order>> obtenerPedidos() async {
    final response = await _client
        .from(_tabla)
        .select()
        .order('id', ascending: true);

    return (response as List<dynamic>)
        .map((map) => Order.fromMap(Map<String, dynamic>.from(map)))
        .toList();
  }

  Future<Order> insertarPedido(Order pedido) async {
    final datos = pedido.toMap()..remove('id');
    final response = await _client
        .from(_tabla)
        .insert(datos)
        .select()
        .single();

    return Order.fromMap(Map<String, dynamic>.from(response));
  }

  Future<void> actualizarPedido(Order pedido) async {
    if (pedido.id == null) return;
    final datos = pedido.toMap()..remove('id');
    await _client
        .from(_tabla)
        .update(datos)
        .eq('id', pedido.id!);
  }

  Future<void> actualizarEstadoEntrega(
    int id,
    String nuevoEstado, {
    String? editadoPor,
  }) async {
    await _client.from(_tabla).update({
      'estadoEntrega': nuevoEstado,
      'editadoPor': ?editadoPor,
    }).eq('id', id);
  }

  Future<void> eliminarPedido(int id) async {
    await _client.from(_tabla).delete().eq('id', id);
  }
}