import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dropdown_button2/dropdown_button2.dart';

import '/database/database.dart';
import '/models/expense.dart';

class AddExpenseScreen extends StatefulWidget {
  final String? selectedCategory;

  const AddExpenseScreen({
    super.key,
    this.selectedCategory,
  });

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}
class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController notesController = TextEditingController();


  DateTime selectedDate = DateTime.now();

  String? selectedCategory;

  @override
  void initState() {
    super.initState();
    selectedCategory = widget.selectedCategory;
  }

  final List<String> categories = [
    "Food",
    "Shopping",
    "Education",
    "Entertainment",
    "Other",
  ];

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> saveExpense() async {
    if (_formKey.currentState!.validate()) {
      Expense expense = Expense(
        title: titleController.text.trim(),
        amount: double.parse(amountController.text),
        category: selectedCategory!,
        date: DateFormat("dd-MM-yyyy").format(selectedDate),
        notes: notesController.text.trim(),
      );

      await DatabaseHelper.instance.insertExpense(expense);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Expense Added Successfully"),
        ),
      );

      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Expense"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              /// Title
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: "Title",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter Title";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              /// Amount
              TextFormField(
                controller: amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: "Amount",
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Enter Amount";
                  }

                  double? amount = double.tryParse(value);

                  if (amount == null || amount <= 0) {
                    return "Enter Valid Amount";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              /// Category Dropdown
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
                  setState(() {
                    selectedCategory = value;
                  });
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

              const SizedBox(height: 20),
              /// Date Picker
              InkWell(
                onTap: pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: "Date",
                    border: OutlineInputBorder(),
                  ),
                  child: Text(
                    DateFormat("dd-MM-yyyy").format(selectedDate),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              /// Notes
              TextFormField(
                controller: notesController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: "Notes (Optional)",
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: saveExpense,
                  child: const Text("Save Expense"),
                ),
              ),

              const SizedBox(height: 15),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text("Cancel"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}