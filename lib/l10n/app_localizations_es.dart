// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Gestión Amasandería';

  @override
  String get bakeryBrand => 'Amasandería La Lela';

  @override
  String get authorizedAccess => 'Acceso Personal Autorizado';

  @override
  String get emailLabel => 'Correo';

  @override
  String get enterEmailError => 'Ingresa tu correo';

  @override
  String get invalidEmailError => 'Ingresa un correo válido';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get enterPasswordError => 'Ingresa tu contraseña';

  @override
  String get loginButton => 'Ingresar';

  @override
  String get invalidCredentials => 'Credenciales incorrectas';

  @override
  String get orderManagement => 'Gestión de Pedidos';

  @override
  String get evaluateAppQa => 'Evaluar App (QA)';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String welcomeUser(String name) {
    return '¡Bienvenido, $name!';
  }

  @override
  String get scheduleOrder => 'Agendar Pedido';

  @override
  String get viewOrders => 'Ver Pedidos';

  @override
  String get newOrder => 'Nuevo Pedido';

  @override
  String get editOrder => 'Editar Pedido';

  @override
  String get clientDataSection => 'DATOS DEL CLIENTE';

  @override
  String get clientName => 'Nombre del cliente';

  @override
  String get requiredHint => 'Obligatorio';

  @override
  String get enterNameError => 'Por favor ingresa el nombre';

  @override
  String get phoneLabel => 'Teléfono';

  @override
  String get optionalHint => 'Opcional';

  @override
  String get pickupDateTimeSection => 'FECHA Y HORA DE RETIRO';

  @override
  String get dateLabel => 'Fecha';

  @override
  String get missingDateError => 'Falta fecha';

  @override
  String get timeLabel => 'Hora';

  @override
  String get missingTimeError => 'Falta hora';

  @override
  String get selectPickupDate => 'Seleccionar fecha de retiro';

  @override
  String get close => 'Cerrar';

  @override
  String get pickupHoursHelp => 'Horario de retiro: 10:00 a 20:00 hrs';

  @override
  String get cancel => 'Cancelar';

  @override
  String get accept => 'Aceptar';

  @override
  String get outOfHoursError =>
      'Horario no disponible. Solo se agendan pedidos entre 10:00 y 20:00 hrs.';

  @override
  String get productDetailsSection => 'DETALLES DEL PRODUCTO';

  @override
  String get doughTypeLabel => 'Tipo de masa:';

  @override
  String get friedDough => 'Frita';

  @override
  String get bakedDough => 'Horno';

  @override
  String get sizeLabel => 'Tamaño:';

  @override
  String get largeSize => 'Grande';

  @override
  String get mediumSize => 'Mediana';

  @override
  String get cocktailSize => 'Cóctel';

  @override
  String diameterText(int cm) {
    return '$cm cm de diámetro';
  }

  @override
  String unitPriceText(int price) {
    return 'Precio: \$$price c/u';
  }

  @override
  String get quantityLabel => 'Cantidad:';

  @override
  String get paymentStatusSection => 'ESTADO DE PAGO';

  @override
  String get unpaidStatus => 'Por pagar';

  @override
  String get paidStatus => 'Pagado';

  @override
  String get orderSummaryTitle => 'DETALLES DEL PEDIDO';

  @override
  String get clientField => 'Cliente';

  @override
  String get pickupField => 'Retiro';

  @override
  String get orderField => 'Encargo';

  @override
  String get subtotalField => 'Subtotal';

  @override
  String totalToPayOnPickup(int amount) {
    return 'TOTAL A PAGAR AL RETIRAR: \$$amount';
  }

  @override
  String get saving => 'Guardando...';

  @override
  String get saveChanges => 'Guardar Cambios';

  @override
  String get saveOrder => 'Guardar Pedido';

  @override
  String get orderHistoryTitle => 'Historial de Pedidos';

  @override
  String get previousDay => 'Día anterior';

  @override
  String get nextDay => 'Día siguiente';

  @override
  String get selectDate => 'Seleccionar fecha';

  @override
  String get previousMonth => 'Mes anterior';

  @override
  String get nextMonth => 'Mes siguiente';

  @override
  String get withScheduledOrders => 'Con pedidos agendados';

  @override
  String get today => 'Hoy';

  @override
  String noOrdersForDate(String date) {
    return 'No hay pedidos para el $date';
  }

  @override
  String get viewDailyTotal => 'Ver Total Pedidos del Día';

  @override
  String totalOrdersLabel(int count) {
    return 'Total Pedidos: $count';
  }

  @override
  String totalDoughsLabel(int count) {
    return 'Total masas: $count';
  }

  @override
  String unitsCount(int count) {
    return '$count unidades';
  }

  @override
  String get orderDetailTitle => 'Detalle del Pedido';

  @override
  String get notRegistered => 'No registrado';

  @override
  String get doughTypeField => 'Tipo de masa';

  @override
  String get sizeField => 'Medida';

  @override
  String get quantityField => 'Cantidad';

  @override
  String get deliveryStatusSection => 'ESTADO DE ENTREGA';

  @override
  String get toPickupStatus => 'Por retirar';

  @override
  String get pickedUpStatus => 'Retirado';

  @override
  String get notPickedUpStatus => 'No retirado';

  @override
  String scheduledBy(String user) {
    return 'Agendado por: $user';
  }

  @override
  String editedBy(String user) {
    return 'Editado por: $user';
  }

  @override
  String get deleteOrder => 'Eliminar Pedido';

  @override
  String deleteOrderConfirm(String client) {
    return '¿Seguro que deseas eliminar el pedido de $client?';
  }

  @override
  String get delete => 'Eliminar';

  @override
  String get language => 'Idioma';
}
