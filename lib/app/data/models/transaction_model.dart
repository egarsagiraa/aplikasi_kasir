class TransactionModel {
  String id;
  String date;
  String cashier;
  String method; // 'CASH' / 'QRIS'
  int subtotal;
  int discount;
  int tax;
  int total;
  int paid;
  int change;
  String status; // 'PAID' / 'VOID'
  List items;

  TransactionModel({
    required this.id,
    required this.date,
    required this.cashier,
    required this.method,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.total,
    required this.paid,
    required this.change,
    this.status = 'PAID',
    required this.items,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date,
    'cashier': cashier,
    'method': method,
    'subtotal': subtotal,
    'discount': discount,
    'tax': tax,
    'total': total,
    'paid': paid,
    'change': change,
    'status': status,
    'items': items,
  };

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(
        id: json['id'],
        date: json['date'],
        cashier: json['cashier'],
        method: json['method'],
        subtotal: json['subtotal'],
        discount: json['discount'] ?? 0,
        tax: json['tax'] ?? 0,
        total: json['total'],
        paid: json['paid'],
        change: json['change'],
        status: json['status'] ?? 'PAID',
        items: List.from(json['items'] ?? []),
      );
}
