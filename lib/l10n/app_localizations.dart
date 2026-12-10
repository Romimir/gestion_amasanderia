import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Gestión Amasandería'**
  String get appTitle;

  /// No description provided for @bakeryBrand.
  ///
  /// In es, this message translates to:
  /// **'Amasandería La Lela'**
  String get bakeryBrand;

  /// No description provided for @authorizedAccess.
  ///
  /// In es, this message translates to:
  /// **'Acceso Personal Autorizado'**
  String get authorizedAccess;

  /// No description provided for @emailLabel.
  ///
  /// In es, this message translates to:
  /// **'Correo'**
  String get emailLabel;

  /// No description provided for @enterEmailError.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu correo'**
  String get enterEmailError;

  /// No description provided for @invalidEmailError.
  ///
  /// In es, this message translates to:
  /// **'Ingresa un correo válido'**
  String get invalidEmailError;

  /// No description provided for @passwordLabel.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get passwordLabel;

  /// No description provided for @enterPasswordError.
  ///
  /// In es, this message translates to:
  /// **'Ingresa tu contraseña'**
  String get enterPasswordError;

  /// No description provided for @loginButton.
  ///
  /// In es, this message translates to:
  /// **'Ingresar'**
  String get loginButton;

  /// No description provided for @invalidCredentials.
  ///
  /// In es, this message translates to:
  /// **'Credenciales incorrectas'**
  String get invalidCredentials;

  /// No description provided for @orderManagement.
  ///
  /// In es, this message translates to:
  /// **'Gestión de Pedidos'**
  String get orderManagement;

  /// No description provided for @evaluateAppQa.
  ///
  /// In es, this message translates to:
  /// **'Evaluar App (QA)'**
  String get evaluateAppQa;

  /// No description provided for @logout.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get logout;

  /// No description provided for @welcomeUser.
  ///
  /// In es, this message translates to:
  /// **'¡Bienvenido, {name}!'**
  String welcomeUser(String name);

  /// No description provided for @scheduleOrder.
  ///
  /// In es, this message translates to:
  /// **'Agendar Pedido'**
  String get scheduleOrder;

  /// No description provided for @viewOrders.
  ///
  /// In es, this message translates to:
  /// **'Ver Pedidos'**
  String get viewOrders;

  /// No description provided for @newOrder.
  ///
  /// In es, this message translates to:
  /// **'Nuevo Pedido'**
  String get newOrder;

  /// No description provided for @editOrder.
  ///
  /// In es, this message translates to:
  /// **'Editar Pedido'**
  String get editOrder;

  /// No description provided for @clientDataSection.
  ///
  /// In es, this message translates to:
  /// **'DATOS DEL CLIENTE'**
  String get clientDataSection;

  /// No description provided for @clientName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del cliente'**
  String get clientName;

  /// No description provided for @requiredHint.
  ///
  /// In es, this message translates to:
  /// **'Obligatorio'**
  String get requiredHint;

  /// No description provided for @enterNameError.
  ///
  /// In es, this message translates to:
  /// **'Por favor ingresa el nombre'**
  String get enterNameError;

  /// No description provided for @phoneLabel.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get phoneLabel;

  /// No description provided for @optionalHint.
  ///
  /// In es, this message translates to:
  /// **'Opcional'**
  String get optionalHint;

  /// No description provided for @pickupDateTimeSection.
  ///
  /// In es, this message translates to:
  /// **'FECHA Y HORA DE RETIRO'**
  String get pickupDateTimeSection;

  /// No description provided for @dateLabel.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get dateLabel;

  /// No description provided for @missingDateError.
  ///
  /// In es, this message translates to:
  /// **'Falta fecha'**
  String get missingDateError;

  /// No description provided for @timeLabel.
  ///
  /// In es, this message translates to:
  /// **'Hora'**
  String get timeLabel;

  /// No description provided for @missingTimeError.
  ///
  /// In es, this message translates to:
  /// **'Falta hora'**
  String get missingTimeError;

  /// No description provided for @selectPickupDate.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar fecha de retiro'**
  String get selectPickupDate;

  /// No description provided for @close.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get close;

  /// No description provided for @pickupHoursHelp.
  ///
  /// In es, this message translates to:
  /// **'Horario de retiro: 10:00 a 20:00 hrs'**
  String get pickupHoursHelp;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @accept.
  ///
  /// In es, this message translates to:
  /// **'Aceptar'**
  String get accept;

  /// No description provided for @outOfHoursError.
  ///
  /// In es, this message translates to:
  /// **'Horario no disponible. Solo se agendan pedidos entre 10:00 y 20:00 hrs.'**
  String get outOfHoursError;

  /// No description provided for @productDetailsSection.
  ///
  /// In es, this message translates to:
  /// **'DETALLES DEL PRODUCTO'**
  String get productDetailsSection;

  /// No description provided for @doughTypeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tipo de masa:'**
  String get doughTypeLabel;

  /// No description provided for @friedDough.
  ///
  /// In es, this message translates to:
  /// **'Frita'**
  String get friedDough;

  /// No description provided for @bakedDough.
  ///
  /// In es, this message translates to:
  /// **'Horno'**
  String get bakedDough;

  /// No description provided for @sizeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tamaño:'**
  String get sizeLabel;

  /// No description provided for @largeSize.
  ///
  /// In es, this message translates to:
  /// **'Grande'**
  String get largeSize;

  /// No description provided for @mediumSize.
  ///
  /// In es, this message translates to:
  /// **'Mediana'**
  String get mediumSize;

  /// No description provided for @cocktailSize.
  ///
  /// In es, this message translates to:
  /// **'Cóctel'**
  String get cocktailSize;

  /// No description provided for @diameterText.
  ///
  /// In es, this message translates to:
  /// **'{cm} cm de diámetro'**
  String diameterText(int cm);

  /// No description provided for @unitPriceText.
  ///
  /// In es, this message translates to:
  /// **'Precio: \${price} c/u'**
  String unitPriceText(int price);

  /// No description provided for @quantityLabel.
  ///
  /// In es, this message translates to:
  /// **'Cantidad:'**
  String get quantityLabel;

  /// No description provided for @paymentStatusSection.
  ///
  /// In es, this message translates to:
  /// **'ESTADO DE PAGO'**
  String get paymentStatusSection;

  /// No description provided for @unpaidStatus.
  ///
  /// In es, this message translates to:
  /// **'Por pagar'**
  String get unpaidStatus;

  /// No description provided for @paidStatus.
  ///
  /// In es, this message translates to:
  /// **'Pagado'**
  String get paidStatus;

  /// No description provided for @orderSummaryTitle.
  ///
  /// In es, this message translates to:
  /// **'DETALLES DEL PEDIDO'**
  String get orderSummaryTitle;

  /// No description provided for @clientField.
  ///
  /// In es, this message translates to:
  /// **'Cliente'**
  String get clientField;

  /// No description provided for @pickupField.
  ///
  /// In es, this message translates to:
  /// **'Retiro'**
  String get pickupField;

  /// No description provided for @orderField.
  ///
  /// In es, this message translates to:
  /// **'Encargo'**
  String get orderField;

  /// No description provided for @subtotalField.
  ///
  /// In es, this message translates to:
  /// **'Subtotal'**
  String get subtotalField;

  /// No description provided for @totalToPayOnPickup.
  ///
  /// In es, this message translates to:
  /// **'TOTAL A PAGAR AL RETIRAR: \${amount}'**
  String totalToPayOnPickup(int amount);

  /// No description provided for @saving.
  ///
  /// In es, this message translates to:
  /// **'Guardando...'**
  String get saving;

  /// No description provided for @saveChanges.
  ///
  /// In es, this message translates to:
  /// **'Guardar Cambios'**
  String get saveChanges;

  /// No description provided for @saveOrder.
  ///
  /// In es, this message translates to:
  /// **'Guardar Pedido'**
  String get saveOrder;

  /// No description provided for @orderHistoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Historial de Pedidos'**
  String get orderHistoryTitle;

  /// No description provided for @previousDay.
  ///
  /// In es, this message translates to:
  /// **'Día anterior'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In es, this message translates to:
  /// **'Día siguiente'**
  String get nextDay;

  /// No description provided for @selectDate.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar fecha'**
  String get selectDate;

  /// No description provided for @previousMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes anterior'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes siguiente'**
  String get nextMonth;

  /// No description provided for @withScheduledOrders.
  ///
  /// In es, this message translates to:
  /// **'Con pedidos agendados'**
  String get withScheduledOrders;

  /// No description provided for @today.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get today;

  /// No description provided for @noOrdersForDate.
  ///
  /// In es, this message translates to:
  /// **'No hay pedidos para el {date}'**
  String noOrdersForDate(String date);

  /// No description provided for @viewDailyTotal.
  ///
  /// In es, this message translates to:
  /// **'Ver Total Pedidos del Día'**
  String get viewDailyTotal;

  /// No description provided for @totalOrdersLabel.
  ///
  /// In es, this message translates to:
  /// **'Total Pedidos: {count}'**
  String totalOrdersLabel(int count);

  /// No description provided for @totalDoughsLabel.
  ///
  /// In es, this message translates to:
  /// **'Total masas: {count}'**
  String totalDoughsLabel(int count);

  /// No description provided for @unitsCount.
  ///
  /// In es, this message translates to:
  /// **'{count} unidades'**
  String unitsCount(int count);

  /// No description provided for @orderDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Detalle del Pedido'**
  String get orderDetailTitle;

  /// No description provided for @notRegistered.
  ///
  /// In es, this message translates to:
  /// **'No registrado'**
  String get notRegistered;

  /// No description provided for @doughTypeField.
  ///
  /// In es, this message translates to:
  /// **'Tipo de masa'**
  String get doughTypeField;

  /// No description provided for @sizeField.
  ///
  /// In es, this message translates to:
  /// **'Medida'**
  String get sizeField;

  /// No description provided for @quantityField.
  ///
  /// In es, this message translates to:
  /// **'Cantidad'**
  String get quantityField;

  /// No description provided for @deliveryStatusSection.
  ///
  /// In es, this message translates to:
  /// **'ESTADO DE ENTREGA'**
  String get deliveryStatusSection;

  /// No description provided for @toPickupStatus.
  ///
  /// In es, this message translates to:
  /// **'Por retirar'**
  String get toPickupStatus;

  /// No description provided for @pickedUpStatus.
  ///
  /// In es, this message translates to:
  /// **'Retirado'**
  String get pickedUpStatus;

  /// No description provided for @notPickedUpStatus.
  ///
  /// In es, this message translates to:
  /// **'No retirado'**
  String get notPickedUpStatus;

  /// No description provided for @scheduledBy.
  ///
  /// In es, this message translates to:
  /// **'Agendado por: {user}'**
  String scheduledBy(String user);

  /// No description provided for @editedBy.
  ///
  /// In es, this message translates to:
  /// **'Editado por: {user}'**
  String editedBy(String user);

  /// No description provided for @deleteOrder.
  ///
  /// In es, this message translates to:
  /// **'Eliminar Pedido'**
  String get deleteOrder;

  /// No description provided for @deleteOrderConfirm.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que deseas eliminar el pedido de {client}?'**
  String deleteOrderConfirm(String client);

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get language;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
