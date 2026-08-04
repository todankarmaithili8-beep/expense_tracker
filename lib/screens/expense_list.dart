import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import '/database/database.dart';
import '/models/expense.dart';
import '/widgets/expense_card.dart';
import 'add_expense.dart';
import 'expense_details.dart';

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  List<Expense> expenses = [];
  List<Expense> filteredExpenses = [];

  final TextEditingController searchController = TextEditingController();

  String selectedCategory = "All";
  DateTime? selectedDate;

  final List<String> categories = [
    "All",
    "Food",
    "Shopping",
    "Education",
    "Entertainment",
    "Other",
  ];

  @override
  void initState() {
    super.initState();
    selectedDate = DateTime.now();
    loadExpenses();
  }
  Future<void> loadExpenses() async {
    expenses = await DatabaseHelper.instance.getExpenses();
    filterExpenses();
  }

  void filterExpenses() {
    filteredExpenses = expenses.where((expense) {
      bool matchesSearch = expense.title
          .toLowerCase()
          .contains(searchController.text.toLowerCase());

      bool matchesCategory =
          selectedCategory == "All" ||
              expense.category == selectedCategory;

      bool matchesDate = true;

      if (selectedDate != null) {
        String date = DateFormat("dd-MM-yyyy").format(selectedDate!);
        matchesDate = expense.date == date;
      }

      return matchesSearch &&
          matchesCategory &&
          matchesDate;
    }).toList();

    setState(() {});
  }

  void searchExpense(String value) {
    filterExpenses();
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      selectedDate = picked;
      filterExpenses();
    }
  }

  void clearFilters() {
    searchController.clear();
    selectedCategory = "All";
    selectedDate = null;
    filterExpenses();
  }

  Future<void> deleteAllExpenses() async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Delete All Expenses"),
          content: const Text(
            "Are you sure you want to delete all expenses?",
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context,false),
              child: const Text("No"),
            ),


            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Delete"),
            ),
          ],
        );
      },
    );
    if (confirm == true) {
      await DatabaseHelper.instance.deleteAllExpenses();
      await loadExpenses();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("All expenses deleted successfully."),
        ),
      );
    }
  }


  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Expense Tracker"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            tooltip: "Delete All",
            onPressed: deleteAllExpenses,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddExpenseScreen(
                selectedCategory:
                selectedCategory == "All"
                    ? null
                    : selectedCategory,
              ),
            ),
          );

          await loadExpenses();
        },
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: searchController,
              onChanged: searchExpense,
              decoration: InputDecoration(
                hintText: "Search Expense",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField2<String>(
              value: selectedCategory,
              isExpanded: true,

              decoration: InputDecoration(
                labelText: "Category",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              // Shows the selected text
              selectedItemBuilder: (context) {
                return categories.map((category) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      category,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                      ),
                    ),
                  );
                }).toList();
              },

              items: List.generate(categories.length, (index) {
                return DropdownMenuItem<String>(
                  value: categories[index],
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    color: index.isEven
                        ? Colors.lightBlue.shade100
                        : Colors.lightGreen.shade100,
                    child: Text(
                      categories[index],
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                      ),
                    ),
                  ),
                );
              }),

              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedCategory = value;
                  });
                  filterExpenses();
                }
              },

              dropdownStyleData: DropdownStyleData(
                maxHeight: 250,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              menuItemStyleData: const MenuItemStyleData(
                padding: EdgeInsets.zero,
              ),
            ),

            const SizedBox(height: 15),

            ListTile(
              tileColor: Colors.grey.shade200,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              title: Text(
                DateFormat("dd-MM-yyyy").format(
                  selectedDate ?? DateTime.now(),
                ),
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: pickDate,
            ),

            const SizedBox(height: 15),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Total Expenses : ${filteredExpenses.length}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 15),

            Expanded(
              child: filteredExpenses.isEmpty
                  ? const Center(
                child: Text(
                  "No Expenses Found",
                  style: TextStyle(fontSize: 20),
                ),
              )
                  : ListView.builder(
                itemCount: filteredExpenses.length,
                itemBuilder: (context, index) {
                  final expense = filteredExpenses[index];

                  return ExpenseCard(
                    expense: expense,
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExpenseDetailsScreen(
                              expense: expense,
                            ),
                          ),
                        );

                        await loadExpenses();
                      },

                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}