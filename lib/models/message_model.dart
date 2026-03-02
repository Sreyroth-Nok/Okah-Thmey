class Message {
  final int id;
  final int senderId;
  final int receiverId;
  final String message;

  Message({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.message,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      senderId: json['sender_id'],
      receiverId: json['receiver_id'],
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'message': message,
    };
  }
}
