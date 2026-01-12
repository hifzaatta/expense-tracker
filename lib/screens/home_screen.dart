import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/expense_service.dart';
import 'package:fl_chart/fl_chart.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ExpenseService service = ExpenseService();

  final months = List.generate(12, (index) => index + 1);
  int selectedMonth = DateTime.now().month;

  final Map<String, Color> categoryColors = {
    "Food": Colors.red,
    "Travel": Colors.blue,
    "Shopping": Colors.green,
    "Salary": Colors.orange,
    "Other": Colors.grey,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Expense Tracker")),
      body: Column(
        children: [
          // Month Filter Dropdown
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                const Text("Filter Month: "),
                DropdownButton<int>(
                  value: selectedMonth,
                  items: months
                      .map((m) => DropdownMenuItem(value: m, child: Text("$m")))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedMonth = value!;
                    });
                  },
                ),
              ],
            ),
          ),
          // Expense Stream
          StreamBuilder<QuerySnapshot>(
            stream: service.getExpenses(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              final expenses = snapshot.data!.docs.where((doc) {
                final date = (doc['date'] as Timestamp).toDate();
                return date.month == selectedMonth;
              }).toList();

              // Income / Expense Totals
              double totalIncome = 0;
              double totalExpense = 0;

              for (var e in expenses) {
                if (e['type'] == 'Income') {
                  totalIncome += (e['amount'] as num).toDouble();
                } else {
                  totalExpense += (e['amount'] as num).toDouble();
                }
              }

              double balance = totalIncome - totalExpense;

              return Expanded(
                child: Column(
                  children: [
                    // Totals
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        "Income: Rs $totalIncome | Expense: Rs $totalExpense | Balance: Rs $balance",
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    // Pie Chart
                    SizedBox(
                      height: 180,
                      child: PieChart(
                        PieChartData(
                          sections: categoryColors.entries.map((entry) {
                            final totalCat = expenses
                                .where((e) => e['category'] == entry.key)
                                .fold(0.0, (prev, e) =>
                                    prev + (e['amount'] as num).toDouble());
                            if (totalCat == 0) return null;
                            return PieChartSectionData(
                              value: totalCat,
                              title: entry.key,
                              color: entry.value,
                            );
                          }).whereType<PieChartSectionData>().toList(),
                          sectionsSpace: 2,
                          centerSpaceRadius: 40,
                        ),
                      ),
                    ),
                    // Expense List
                    Expanded(
                      child: ListView.builder(
                        itemCount: expenses.length,
                        itemBuilder: (context, index) {
                          final e = expenses[index];
                          return ListTile(
                            // leading: Icon(
                            //   (categoryColors[e['category']] as Color? ??
                            //       Colors.grey) as IconData?,
                            // ),
                            title: Text(e['title']),
                            subtitle:
                                Text("${e['category']} | ${e['type']}"),
                            trailing: Text("Rs ${e['amount']}"),
                            onLongPress: () {
                              service.deleteExpense(e.id);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.pushNamed(context, '/add');
        },
      ),
    );
  }
}
