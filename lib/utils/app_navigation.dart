import 'package:flutter/material.dart';

import '../screens/analytics_page.dart';
import '../screens/bill_upload_page.dart';
import '../screens/category_page.dart';
import '../screens/dashboard_page.dart';
import '../screens/profile_page.dart';

Future<void> handleBottomNavTap(
  BuildContext context, {
  required int index,
  required int currentIndex,
}) async {
  if (index == currentIndex) {
    return;
  }

  final Widget destination;
  switch (index) {
    case 0:
      destination = const DashboardPage();
      break;
    case 1:
      destination = const CategoryPage();
      break;
    case 2:
      destination = const BillUploadPage();
      break;
    case 3:
      destination = const AnalyticsPage();
      break;
    case 4:
      destination = const ProfilePage();
      break;
    default:
      return;
  }

  await Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => destination),
  );
}
