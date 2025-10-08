import 'package:flutter/material.dart';
import 'services/auth_service.dart';
import 'screens/auth_screen.dart';
import 'screens/expense_list_screen.dart';

void main() {
  runApp(ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: FutureBuilder(
        future: AuthService().isLoggedIn(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          } else {
            final isLoggedIn = snapshot.data ?? false;
            return isLoggedIn ? ExpenseListScreen() : AuthScreen();
          }
        },
      ),
      // Remove the routes property to avoid conflict with home
    );
  }
}
