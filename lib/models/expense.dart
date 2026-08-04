class Expense {
  int? id;
  String title;
  double amount;
  String category;
  String date;
  String notes;

  Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "title": title,
      "amount": amount,
      "category": category,
      "date": date,
      "notes": notes,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map["id"],
      title: map["title"],
      amount: map["amount"],
      category: map["category"],
      date: map["date"],
      notes: map["notes"] ?? "",
    );

  }
}