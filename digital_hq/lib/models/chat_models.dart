class ChatUser {
  final String id;
  final String name;
  final String email;
  final String? avatar;
  final bool isOnline;
  final String department;

  ChatUser({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
    required this.isOnline,
    required this.department,
  });
}

class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime timestamp;
  final MessageType type;
  final String? fileUrl;
  final String? fileName;
  final bool isRead;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
    this.type = MessageType.text,
    this.fileUrl,
    this.fileName,
    this.isRead = false,
  });
}

class ChatChannel {
  final String id;
  final String name;
  final ChannelType type;
  final List<String> memberIds;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;

  ChatChannel({
    required this.id,
    required this.name,
    required this.type,
    required this.memberIds,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount = 0,
  });
}

enum MessageType {
  text,
  image,
  file,
  system,
}

enum ChannelType {
  direct,
  group,
  department,
}
