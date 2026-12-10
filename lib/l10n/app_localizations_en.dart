// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Bakery Management';

  @override
  String get bakeryBrand => 'La Lela Bakery';

  @override
  String get authorizedAccess => 'Authorized Personnel Access';

  @override
  String get emailLabel => 'Email';

  @override
  String get enterEmailError => 'Enter your email';

  @override
  String get invalidEmailError => 'Enter a valid email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get enterPasswordError => 'Enter your password';

  @override
  String get loginButton => 'Sign In';

  @override
  String get invalidCredentials => 'Invalid credentials';

  @override
  String get orderManagement => 'Order Management';

  @override
  String get evaluateAppQa => 'Evaluate App (QA)';

  @override
  String get logout => 'Log out';

  @override
  String welcomeUser(String name) {
    return 'Welcome, $name!';
  }

  @override
  String get scheduleOrder => 'Schedule Order';

  @override
  String get viewOrders => 'View Orders';

  @override
  String get newOrder => 'New Order';

  @override
  String get editOrder => 'Edit Order';

  @override
  String get clientDataSection => 'CLIENT DETAILS';

  @override
  String get clientName => 'Client name';

  @override
  String get requiredHint => 'Required';

  @override
  String get enterNameError => 'Please enter the client name';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get optionalHint => 'Optional';

  @override
  String get pickupDateTimeSection => 'PICKUP DATE AND TIME';

  @override
  String get dateLabel => 'Date';

  @override
  String get missingDateError => 'Missing date';

  @override
  String get timeLabel => 'Time';

  @override
  String get missingTimeError => 'Missing time';

  @override
  String get selectPickupDate => 'Select pickup date';

  @override
  String get close => 'Close';

  @override
  String get pickupHoursHelp => 'Pickup hours: 10:00 AM to 8:00 PM';

  @override
  String get cancel => 'Cancel';

  @override
  String get accept => 'Confirm';

  @override
  String get outOfHoursError =>
      'Unavailable time. Orders can only be scheduled between 10:00 and 20:00.';

  @override
  String get productDetailsSection => 'PRODUCT DETAILS';

  @override
  String get doughTypeLabel => 'Dough type:';

  @override
  String get friedDough => 'Fried';

  @override
  String get bakedDough => 'Baked';

  @override
  String get sizeLabel => 'Size:';

  @override
  String get largeSize => 'Large';

  @override
  String get mediumSize => 'Medium';

  @override
  String get cocktailSize => 'Cocktail';

  @override
  String diameterText(int cm) {
    return '$cm cm diameter';
  }

  @override
  String unitPriceText(int price) {
    return 'Price: \$$price each';
  }

  @override
  String get quantityLabel => 'Quantity:';

  @override
  String get paymentStatusSection => 'PAYMENT STATUS';

  @override
  String get unpaidStatus => 'Unpaid';

  @override
  String get paidStatus => 'Paid';

  @override
  String get orderSummaryTitle => 'ORDER SUMMARY';

  @override
  String get clientField => 'Client';

  @override
  String get pickupField => 'Pickup';

  @override
  String get orderField => 'Order';

  @override
  String get subtotalField => 'Subtotal';

  @override
  String totalToPayOnPickup(int amount) {
    return 'TOTAL DUE AT PICKUP: \$$amount';
  }

  @override
  String get saving => 'Saving...';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get saveOrder => 'Save Order';

  @override
  String get orderHistoryTitle => 'Order History';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get selectDate => 'Select date';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get withScheduledOrders => 'With scheduled orders';

  @override
  String get today => 'Today';

  @override
  String noOrdersForDate(String date) {
    return 'No orders for $date';
  }

  @override
  String get viewDailyTotal => 'View Daily Order Total';

  @override
  String totalOrdersLabel(int count) {
    return 'Total Orders: $count';
  }

  @override
  String totalDoughsLabel(int count) {
    return 'Total doughs: $count';
  }

  @override
  String unitsCount(int count) {
    return '$count units';
  }

  @override
  String get orderDetailTitle => 'Order Details';

  @override
  String get notRegistered => 'Not registered';

  @override
  String get doughTypeField => 'Dough type';

  @override
  String get sizeField => 'Size';

  @override
  String get quantityField => 'Quantity';

  @override
  String get deliveryStatusSection => 'DELIVERY STATUS';

  @override
  String get toPickupStatus => 'To pickup';

  @override
  String get pickedUpStatus => 'Picked up';

  @override
  String get notPickedUpStatus => 'Not picked up';

  @override
  String scheduledBy(String user) {
    return 'Scheduled by: $user';
  }

  @override
  String editedBy(String user) {
    return 'Edited by: $user';
  }

  @override
  String get deleteOrder => 'Delete Order';

  @override
  String deleteOrderConfirm(String client) {
    return 'Are you sure you want to delete $client\'s order?';
  }

  @override
  String get delete => 'Delete';

  @override
  String get language => 'Language';
}
