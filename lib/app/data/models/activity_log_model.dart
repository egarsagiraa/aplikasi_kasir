class ActivityLogModel {
  String id;
  String user;
  String role;
  String action;
  String detail;
  String timestamp;

  ActivityLogModel({
    required this.id,
    required this.user,
    required this.role,
    required this.action,
    required this.detail,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'user': user,
    'role': role,
    'action': action,
    'detail': detail,
    'timestamp': timestamp,
  };

  factory ActivityLogModel.fromJson(Map<String, dynamic> json) =>
      ActivityLogModel(
        id: json['id'],
        user: json['user'],
        role: json['role'],
        action: json['action'],
        detail: json['detail'],
        timestamp: json['timestamp'],
      );
}
