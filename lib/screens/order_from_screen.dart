import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../models/order_model.dart';
import '../viewmodel/order_viewmodel.dart';
import 'package:gestion_amasanderia/viewmodel/auth_viewmodel.dart';

class OrderFormScreen extends StatefulWidget {
  final Order? pedidoEditar;

  const OrderFormScreen({super.key, this.pedidoEditar});

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _clienteController = TextEditingController();
  final TextEditingController _contactoController = TextEditingController();
  final TextEditingController _cantidadController =
      TextEditingController(text: '0');

  final TextEditingController _fechaController = TextEditingController();
  final TextEditingController _horaController = TextEditingController();

  DateTime? _fechaSeleccionada;
  TimeOfDay? _horaSeleccionada;

  String _tipoMasa = 'Frita';
  String _medidaMasa = 'Grande';
  String _estadoPago = 'Por pagar';
  String _estadoEntrega = 'Por retirar';
  bool _guardando = false;

  OverlayEntry? _notificacionActual;
  Timer? _timerCantidad;

  bool get _esEdicion => widget.pedidoEditar != null;

  @override
  void initState() {
    super.initState();

    final pedido = widget.pedidoEditar;
    if (pedido != null) {
      _clienteController.text = pedido.cliente;

      final tel = pedido.contacto.trim();
      if (tel.length == 9 && tel.startsWith('9')) {
        _contactoController.text = tel.substring(1);
      } else {
        _contactoController.text = tel;
      }

      _fechaController.text = pedido.fecha;
      _fechaSeleccionada = _parseFecha(pedido.fecha);

      _horaController.text = pedido.hora;
      _horaSeleccionada = _parseHora(pedido.hora);

      _tipoMasa = pedido.tipoMasa;
      _medidaMasa = pedido.medidaMasa;
      _cantidadController.text = pedido.cantidad.toString();
      _estadoPago = pedido.estadoPago;
      _estadoEntrega = pedido.estadoEntrega;
    }

    _cantidadController.addListener(() => setState(() {}));
    _clienteController.addListener(() => setState(() {}));
  }

  DateTime? _parseFecha(String fechaStr) {
    final partes = fechaStr.trim().split('/');
    if (partes.length == 3) {
      final dia = int.tryParse(partes[0]);
      final mes = int.tryParse(partes[1]);
      final anio = int.tryParse(partes[2]);
      if (dia != null && mes != null && anio != null) {
        return DateTime(anio, mes, dia);
      }
    }
    return null;
  }

  TimeOfDay? _parseHora(String horaStr) {
    final partes = horaStr.trim().split(':');
    if (partes.length == 2) {
      final hora = int.tryParse(partes[0]);
      final minuto = int.tryParse(partes[1]);
      if (hora != null && minuto != null) {
        return TimeOfDay(hour: hora, minute: minuto);
      }
    }
    return null;
  }

  @override
  void dispose() {
    _timerCantidad?.cancel();
    if (_notificacionActual?.mounted ?? false) {
      _notificacionActual!.remove();
    }
    _clienteController.dispose();
    _contactoController.dispose();
    _cantidadController.dispose();
    _fechaController.dispose();
    _horaController.dispose();
    super.dispose();
  }

  int _getPrecioUnidad(String tipoMasa, String medidaMasa) {
    if (medidaMasa == 'Coctel') return tipoMasa == 'Horno' ? 190 : 180;
    if (medidaMasa == 'Mediana') return tipoMasa == 'Horno' ? 210 : 200;
    return 220;
  }

  String _getDiametro(AppLocalizations l10n, String medidaMasa) {
    if (medidaMasa == 'Coctel') return l10n.diameterText(11);
    if (medidaMasa == 'Mediana') return l10n.diameterText(15);
    return l10n.diameterText(20);
  }

  String _traducirTipoMasa(AppLocalizations l10n, String valor) =>
      valor == 'Horno' ? l10n.bakedDough : l10n.friedDough;

  String _traducirMedida(AppLocalizations l10n, String valor) {
    if (valor == 'Coctel') return l10n.cocktailSize;
    if (valor == 'Mediana') return l10n.mediumSize;
    return l10n.largeSize;
  }

  String _traducirPago(AppLocalizations l10n, String valor) =>
      valor == 'Pagado' ? l10n.paidStatus : l10n.unpaidStatus;

  void _incrementarCantidad() {
    int actual = int.tryParse(_cantidadController.text) ?? 0;
    int siguiente = ((actual ~/ 10) + 1) * 10;
    _cantidadController.text = siguiente.toString();
  }

  void _decrementarCantidad() {
    int actual = int.tryParse(_cantidadController.text) ?? 0;
    int anterior = ((actual - 1) ~/ 10) * 10;
    if (anterior < 0) anterior = 0;
    _cantidadController.text = anterior.toString();
  }

  void _iniciarRepeticionCantidad(VoidCallback accion) {
    _timerCantidad?.cancel();
    _timerCantidad = Timer.periodic(const Duration(milliseconds: 120), (_) {
      accion();
    });
  }

  void _detenerRepeticionCantidad() {
    _timerCantidad?.cancel();
    _timerCantidad = null;
  }

  void _mostrarNotificacionSuperior(
    String mensaje, {
    IconData icono = Icons.info_outline,
  }) {
    if (!mounted) return;

    if (_notificacionActual?.mounted ?? false) {
      _notificacionActual!.remove();
    }
    _notificacionActual = null;

    final mediaQuery = MediaQuery.of(context);
    final double espacioSuperior = mediaQuery.padding.top + kToolbarHeight;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => Positioned(
        top: espacioSuperior + 12,
        left: 16,
        right: 16,
        child: Material(
          color: Colors.black,
          elevation: 6,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(icono, color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    mensaje,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    _notificacionActual = entry;
    Overlay.of(context).insert(entry);

    Future.delayed(const Duration(seconds: 3), () {
      if (entry.mounted) {
        entry.remove();
      }
      if (_notificacionActual == entry) {
        _notificacionActual = null;
      }
    });
  }

  Future<void> _seleccionarFecha(
      BuildContext context, Color colorPrimario) async {
    final l10n = AppLocalizations.of(context)!;
    final DateTime hoy = DateTime.now();
    final DateTime hoySinHora = DateTime(hoy.year, hoy.month, hoy.day);
    final DateTime fechaInicial = _fechaSeleccionada ?? hoySinHora;
    final DateTime primeraFecha =
        fechaInicial.isBefore(hoySinHora) ? fechaInicial : hoySinHora;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: SizedBox(
            width: 328,
            child: Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.light(
                  primary: colorPrimario,
                  onPrimary: Colors.white,
                  onSurface: Colors.black87,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
                    decoration: BoxDecoration(
                      color: colorPrimario,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.selectPickupDate,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          tooltip: l10n.close,
                          onPressed: () => Navigator.pop(dialogContext),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 305,
                    child: CalendarDatePicker(
                      initialDate: fechaInicial,
                      firstDate: primeraFecha,
                      lastDate: DateTime(hoy.year + 1),
                      onDateChanged: (fechaElegida) {
                        final String dia =
                            fechaElegida.day.toString().padLeft(2, '0');
                        final String mes =
                            fechaElegida.month.toString().padLeft(2, '0');
                        final String anio = fechaElegida.year.toString();

                        setState(() {
                          _fechaSeleccionada = fechaElegida;
                          _fechaController.text = '$dia/$mes/$anio';
                        });
                        Navigator.pop(dialogContext);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _seleccionarHora(
      BuildContext context, Color colorPrimario) async {
    final l10n = AppLocalizations.of(context)!;
    final TimeOfDay? horaElegida = await showTimePicker(
      context: context,
      initialTime: _horaSeleccionada ?? const TimeOfDay(hour: 10, minute: 0),
      helpText: l10n.pickupHoursHelp,
      cancelText: l10n.cancel,
      confirmText: l10n.accept,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: colorPrimario,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
            child: child!,
          ),
        );
      },
    );

    if (horaElegida != null) {
      final bool dentroDeHorario =
          (horaElegida.hour >= 10 && horaElegida.hour < 20) ||
              (horaElegida.hour == 20 && horaElegida.minute == 0);

      if (!dentroDeHorario) {
        _mostrarNotificacionSuperior(
          l10n.outOfHoursError,
          icono: Icons.access_time_filled,
        );
        return;
      }

      final String hora = horaElegida.hour.toString().padLeft(2, '0');
      final String minuto = horaElegida.minute.toString().padLeft(2, '0');

      setState(() {
        _horaSeleccionada = horaElegida;
        _horaController.text = '$hora:$minuto';
      });
    }
  }

  Future<void> _guardarPedido(int cantidad, int totalMasas) async {
    if (_guardando) return;

    final l10n = AppLocalizations.of(context)!;
    final bool formularioValido = _formKey.currentState!.validate();
    final List<String> faltantes = [];

    if (_clienteController.text.trim().isEmpty) {
      faltantes.add(l10n.clientName);
    }
    if (_fechaController.text.isEmpty) {
      faltantes.add(l10n.dateLabel);
    }
    if (_horaController.text.isEmpty) {
      faltantes.add(l10n.timeLabel);
    }
    if (cantidad <= 0) {
      faltantes.add(l10n.quantityField);
    }

    if (!formularioValido || faltantes.isNotEmpty) {
      final String mensaje = faltantes.isNotEmpty
          ? '${l10n.saveOrder}: ${faltantes.join(' - ')}.'
          : '8 digits required';

      _mostrarNotificacionSuperior(
        mensaje,
        icono: Icons.warning_amber_rounded,
      );
      return;
    }

    setState(() => _guardando = true);

    try {
      final String telefonoDigitos = _contactoController.text.trim();
      final String contactoCompleto =
          telefonoDigitos.isNotEmpty ? '9$telefonoDigitos' : '';

      final viewModel = context.read<OrderViewModel>();
      final String empleadoActual =
          context.read<AuthViewModel>().nombreEmpleado;

      if (_esEdicion) {
        final original = widget.pedidoEditar!;
        final bool huboCambios =
            original.cliente != _clienteController.text.trim() ||
                original.contacto != contactoCompleto ||
                original.fecha != _fechaController.text ||
                original.hora != _horaController.text ||
                original.tipoMasa != _tipoMasa ||
                original.medidaMasa != _medidaMasa ||
                original.cantidad != cantidad ||
                original.estadoPago != _estadoPago ||
                original.estadoEntrega != _estadoEntrega ||
                original.total != totalMasas;

        final Order pedidoActualizado = original.copyWith(
          cliente: _clienteController.text.trim(),
          contacto: contactoCompleto,
          fecha: _fechaController.text,
          hora: _horaController.text,
          tipoMasa: _tipoMasa,
          medidaMasa: _medidaMasa,
          cantidad: cantidad,
          estadoPago: _estadoPago,
          estadoEntrega: _estadoEntrega,
          total: totalMasas,
          creadoPor: original.creadoPor,
          editadoPor: huboCambios ? empleadoActual : original.editadoPor,
        );

        await viewModel.actualizarPedido(pedidoActualizado);

        if (!mounted) return;
        if (_notificacionActual?.mounted ?? false) {
          _notificacionActual!.remove();
          _notificacionActual = null;
        }
        Navigator.pop(context, pedidoActualizado);
      } else {
        final Order nuevoPedido = Order(
          cliente: _clienteController.text.trim(),
          contacto: contactoCompleto,
          fecha: _fechaController.text,
          hora: _horaController.text,
          tipoMasa: _tipoMasa,
          medidaMasa: _medidaMasa,
          cantidad: cantidad,
          estadoPago: _estadoPago,
          estadoEntrega: 'Por retirar',
          total: totalMasas,
          creadoPor: empleadoActual,
          editadoPor: null,
        );

        await viewModel.agregarPedido(nuevoPedido);

        if (!mounted) return;
        if (_notificacionActual?.mounted ?? false) {
          _notificacionActual!.remove();
          _notificacionActual = null;
        }
        Navigator.pop(context, true);
      }
    } finally {
      if (mounted) {
        setState(() => _guardando = false);
      }
    }
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildTamanoOption(AppLocalizations l10n, String medida) {
    int precio = _getPrecioUnidad(_tipoMasa, medida);
    String descripcion = _getDiametro(l10n, medida);

    return RadioListTile<String>(
      title: Text(
        _traducirMedida(l10n, medida),
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text('$descripcion\n${l10n.unitPriceText(precio)}'),
      value: medida,
    );
  }

  Widget _buildDetalleFila(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$etiqueta: ',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    int cantidad = int.tryParse(_cantidadController.text) ?? 0;
    int precioUnidad = _getPrecioUnidad(_tipoMasa, _medidaMasa);
    int totalMasas = cantidad * precioUnidad;
    int totalAPagar = _estadoPago == 'Pagado' ? 0 : totalMasas;

    final theme = Theme.of(context);
    final tema = theme.colorScheme;
    final moradoPrincipal =
        theme.appBarTheme.backgroundColor ?? tema.primary;

    final String nombreResumen = _clienteController.text.trim();

    String retiroResumen = '';
    if (_fechaController.text.isNotEmpty && _horaController.text.isNotEmpty) {
      retiroResumen = '${_fechaController.text} - ${_horaController.text} hrs';
    } else if (_fechaController.text.isNotEmpty) {
      retiroResumen = _fechaController.text;
    } else if (_horaController.text.isNotEmpty) {
      retiroResumen = '${_horaController.text} hrs';
    }

    final String encargoResumen = cantidad > 0
        ? '$cantidad x ${_traducirTipoMasa(l10n, _tipoMasa)} - ${_traducirMedida(l10n, _medidaMasa)}'
        : '';

    final String subtotalResumen = cantidad > 0
        ? '\$${totalMasas.toStringAsFixed(0)} - ${_traducirPago(l10n, _estadoPago)}'
        : '';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _esEdicion ? l10n.editOrder : l10n.newOrder,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildSectionTitle(l10n.clientDataSection),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _clienteController,
                        decoration: InputDecoration(
                          labelText: l10n.clientName,
                          hintText: l10n.requiredHint,
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.person),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return l10n.enterNameError;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _contactoController,
                        keyboardType: TextInputType.number,
                        maxLength: 8,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: InputDecoration(
                          labelText: l10n.phoneLabel,
                          hintText: l10n.optionalHint,
                          floatingLabelBehavior: FloatingLabelBehavior.always,
                          border: const OutlineInputBorder(),
                          counterText: '',
                          prefixIconConstraints: const BoxConstraints(
                            minWidth: 0,
                            minHeight: 0,
                          ),
                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(left: 12, right: 4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.phone),
                                SizedBox(width: 12),
                                Text(
                                  '+56 9 ',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) return null;
                          if (value.length != 8) {
                            return '8 digits';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              _buildSectionTitle(l10n.pickupDateTimeSection),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          controller: _fechaController,
                          readOnly: true,
                          onTap: () =>
                              _seleccionarFecha(context, moradoPrincipal),
                          decoration: InputDecoration(
                            labelText: l10n.dateLabel,
                            hintText: 'dd/mm/aaaa',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.calendar_today),
                          ),
                          validator: (value) => value == null || value.isEmpty
                              ? l10n.missingDateError
                              : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          controller: _horaController,
                          readOnly: true,
                          onTap: () =>
                              _seleccionarHora(context, moradoPrincipal),
                          decoration: InputDecoration(
                            labelText: l10n.timeLabel,
                            hintText: '10:00 - 20:00',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.access_time),
                          ),
                          validator: (value) => value == null || value.isEmpty
                              ? l10n.missingTimeError
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              _buildSectionTitle(l10n.productDetailsSection),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.doughTypeLabel,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      RadioGroup<String>(
                        groupValue: _tipoMasa,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _tipoMasa = value);
                          }
                        },
                        child: Row(
                          children: [
                            Expanded(
                              child: RadioListTile<String>(
                                title: Text(
                                  l10n.friedDough,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                value: 'Frita',
                              ),
                            ),
                            Expanded(
                              child: RadioListTile<String>(
                                title: Text(
                                  l10n.bakedDough,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                value: 'Horno',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(),
                      Text(
                        l10n.sizeLabel,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      RadioGroup<String>(
                        groupValue: _medidaMasa,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _medidaMasa = value);
                          }
                        },
                        child: Column(
                          children: [
                            _buildTamanoOption(l10n, 'Grande'),
                            _buildTamanoOption(l10n, 'Mediana'),
                            _buildTamanoOption(l10n, 'Coctel'),
                          ],
                        ),
                      ),
                      const Divider(),
                      Text(
                        l10n.quantityLabel,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onLongPressStart: (_) =>
                                _iniciarRepeticionCantidad(_decrementarCantidad),
                            onLongPressEnd: (_) => _detenerRepeticionCantidad(),
                            onLongPressCancel: _detenerRepeticionCantidad,
                            child: IconButton(
                              icon: Icon(
                                Icons.remove_circle,
                                color: moradoPrincipal,
                                size: 40,
                              ),
                              onPressed: _decrementarCantidad,
                            ),
                          ),
                          SizedBox(
                            width: 80,
                            child: TextFormField(
                              controller: _cantidadController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                              decoration: InputDecoration(
                                border: OutlineInputBorder(
                                  borderSide: BorderSide(color: moradoPrincipal),
                                ),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onLongPressStart: (_) =>
                                _iniciarRepeticionCantidad(_incrementarCantidad),
                            onLongPressEnd: (_) => _detenerRepeticionCantidad(),
                            onLongPressCancel: _detenerRepeticionCantidad,
                            child: IconButton(
                              icon: Icon(
                                Icons.add_circle,
                                color: moradoPrincipal,
                                size: 40,
                              ),
                              onPressed: _incrementarCantidad,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              _buildSectionTitle(l10n.paymentStatusSection),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: RadioGroup<String>(
                    groupValue: _estadoPago,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _estadoPago = value);
                      }
                    },
                    child: Column(
                      children: [
                        RadioListTile<String>(
                          title: Text(l10n.unpaidStatus),
                          value: 'Por pagar',
                        ),
                        RadioListTile<String>(
                          title: Text(l10n.paidStatus),
                          value: 'Pagado',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: tema.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: moradoPrincipal),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        l10n.orderSummaryTitle,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: moradoPrincipal,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildDetalleFila(l10n.clientField, nombreResumen),
                    _buildDetalleFila(l10n.pickupField, retiroResumen),
                    _buildDetalleFila(l10n.orderField, encargoResumen),
                    _buildDetalleFila(l10n.subtotalField, subtotalResumen),
                    const Divider(),
                    Center(
                      child: Text(
                        l10n.totalToPayOnPickup(totalAPagar),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: moradoPrincipal,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: _guardando
                    ? null
                    : () => _guardarPedido(cantidad, totalMasas),
                icon: const Icon(Icons.save),
                label: Text(
                  _guardando
                      ? l10n.saving
                      : (_esEdicion ? l10n.saveChanges : l10n.saveOrder),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}