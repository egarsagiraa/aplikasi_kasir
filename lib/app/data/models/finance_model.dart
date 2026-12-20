class FinanceModel {
  String id;
  String title;
  int amount;
  String type; // 'INCOME' (Pemasukan) atau 'EXPENSE' (Pengeluaran)
  String date;
  String shift;

  FinanceModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.date,
    this.shift = '-',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'amount': amount,
    'type': type,
    'date': date,
    'shift': shift,
  };

  factory FinanceModel.fromJson(Map<String, dynamic> json) => FinanceModel(
    id: json['id']?.toString() ?? '',
    title: json['title']?.toString() ?? '',
    amount: json['amount'] ?? 0,
    type: json['type']?.toString() ?? 'EXPENSE',
    date: json['date']?.toString() ?? '',
    shift: json['shift']?.toString() ?? '-',
  );
}