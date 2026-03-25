import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../services/expense_service.dart';
import '../widgets/expense_card.dart';
import '../widgets/add_expense_dialog.dart';

// Ana ekran - tüm harcamaları listeleyen ve yeni ekleme yapılan sayfa
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseService>(
      builder: (context, expenseService, child) {
        final expenses = expenseService.expenses;

        return Scaffold(
          // Üst app bar
          appBar: AppBar(
            title: const Text(
              'Expense Tracker',
              style: TextStyle(color: Colors.white),
            ),
            centerTitle: true,
            elevation: 0,
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    Colors.tealAccent, // Dark Blue
                    Colors.teal, // Teal
                    Colors.tealAccent, // Light Teal
                  ],
                ),
              ),
            ),
          ),

          // Ana içerik
          body: Column(
            children: [
              // Toplam harcama kartı (üst kısım)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.tealAccent, Colors.teal, Colors.tealAccent],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.teal,
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'Total Amount',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${expenseService.totalExpenses.toStringAsFixed(2)} tmt',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Harcamalar listesi başlığı
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Text(
                      'Recent Expenses',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Harcamalar listesi
              Expanded(
                child: expenses.isEmpty
                    ? const Center(
                        child: Text(
                          'No expenses added yet',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: expenses.length,
                        itemBuilder: (context, index) {
                          // Her harcama için kart oluştur
                          return ExpenseCard(
                            expense: expenses[index],
                            onDelete: () =>
                                _deleteExpense(context, expenses[index].id),
                          );
                        },
                      ),
              ),
            ],
          ),

          // Yeni harcama ekleme butonu (sağ alt köşe)
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAddExpenseDialog(context),
            backgroundColor: Colors.teal,
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text(
              'New expense',
              style: TextStyle(color: Colors.white),
            ),
          ),
        );
      },
    );
  }

  // Yeni harcama ekleme dialogunu açan fonksiyon
  void _showAddExpenseDialog(BuildContext context) async {
    // Dialog'u aç ve sonucu bekle
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const AddExpenseDialog(),
    );

    // Eğer kullanıcı kaydet dediyse (result null değilse)
    if (result != null) {
      final expenseService = Provider.of<ExpenseService>(
        context,
        listen: false,
      );
      expenseService.addExpense(
        Expense(
          id: DateTime.now().toString(), // Basit ID oluşturma
          title: result['title'] as String,
          amount: result['amount'] as double,
          date: DateTime.now(),
          category: result['category'] as String,
        ),
      );
    }
  }

  // Harcama silme fonksiyonu
  void _deleteExpense(BuildContext context, String id) {
    final expenseService = Provider.of<ExpenseService>(context, listen: false);
    expenseService.deleteExpense(id);
  }
}
