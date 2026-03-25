import 'package:expense_tracker/screens/home_screen.dart';
import 'package:expense_tracker/services/expense_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize expense service and load data from local storage
  final expenseService = ExpenseService();
  await expenseService.loadExpenses();

  runApp(
    ChangeNotifierProvider(create: (_) => expenseService, child: const MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Expense Tracker',
      home: HomeScreen(),
    );
  }
}
