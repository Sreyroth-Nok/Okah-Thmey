class Notification {
  final int id;
  final int userId;
  final String type;
  final String message;

  Notification({
    required this.id,
    required this.userId,
    required this.type,
    required this.message,
  });

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: json['id'],
      userId: json['user_id'],
      type: json['type'],
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'message': message,
    };
  }
}
