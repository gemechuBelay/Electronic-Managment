// lib/screens/team_chat_screen.dart - AI Chat Integration
import 'package:flutter/material.dart';

class TeamChatScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  final bool isAdmin;

  const TeamChatScreen({super.key, required this.user, required this.isAdmin});

  @override
  State<TeamChatScreen> createState() => _TeamChatScreenState();
}

class _TeamChatScreenState extends State<TeamChatScreen> {
  final List<ChatMessage> _messages = [];
  final TextEditingController _messageController = TextEditingController();
  bool _aiAssistantEnabled = true;

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final newMessage = ChatMessage(
      text: _messageController.text,
      isUser: true,
      timestamp: DateTime.now(),
      sender: widget.user['name'],
    );

    setState(() {
      _messages.add(newMessage);
      _messageController.clear();
    });

    // AI Response simulation
    if (_aiAssistantEnabled) {
      _generateAIResponse(newMessage.text);
    }
  }

  void _generateAIResponse(String userMessage) {
    Future.delayed(const Duration(seconds: 1), () {
      String aiResponse = _getAIResponse(userMessage);

      setState(() {
        _messages.add(ChatMessage(
          text: aiResponse,
          isUser: false,
          timestamp: DateTime.now(),
          sender: "eWoreda AI Assistant",
        ));
      });
    });
  }

  String _getAIResponse(String message) {
    message = message.toLowerCase();

    if (message.contains("attendance") || message.contains("clock")) {
      return "I can help with attendance! You can clock in/out from the Attendance screen. Would you like me to navigate you there?";
    } else if (message.contains("leave") || message.contains("vacation")) {
      return "For leave requests, please use the Leave Management screen. I can help you apply for leave if you need assistance!";
    } else if (message.contains("salary") || message.contains("payroll")) {
      return "Payroll information is available in the Payroll section. Your payslips and payment history are stored there.";
    } else if (message.contains("report") || message.contains("analytics")) {
      return "Check the Reports & Analytics screen for detailed insights about attendance, performance, and team statistics.";
    } else if (message.contains("hello") || message.contains("hi")) {
      return "Hello ${widget.user['name']}! 👋 I'm your eWoreda AI assistant. How can I help you today?";
    } else {
      return "I understand you're asking about \"$message\". As your eWoreda assistant, I can help with attendance, leave, payroll, and general HR queries. How else can I assist you?";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Team Chat with AI Assistant'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          Switch(
            value: _aiAssistantEnabled,
            onChanged: (value) {
              setState(() {
                _aiAssistantEnabled = value;
              });
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // AI Assistant Status
          if (_aiAssistantEnabled)
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.green[50],
              child: Row(
                children: [
                  const Icon(Icons.smart_toy, color: Colors.green),
                  const SizedBox(width: 8),
                  const Text('AI Assistant is active',
                      style: TextStyle(
                          color: Colors.green, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Chip(
                    label: const Text('ONLINE',
                        style: TextStyle(color: Colors.white, fontSize: 10)),
                    backgroundColor: Colors.green[400],
                  ),
                ],
              ),
            ),

          // Messages List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              reverse: true,
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[_messages.length - 1 - index];
                return _buildMessageBubble(message);
              },
            ),
          ),

          // Input Area
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: _aiAssistantEnabled
                          ? 'Type a message... (AI Assistant is ready to help!)'
                          : 'Type a message...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Colors.teal,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.teal,
              child: const Icon(Icons.smart_toy, size: 16, color: Colors.white),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: message.isUser ? Colors.teal[100] : Colors.grey[100],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!message.isUser)
                    Text(
                      message.sender,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.teal,
                      ),
                    ),
                  Text(message.text),
                  const SizedBox(height: 4),
                  Text(
                    '${message.timestamp.hour}:${message.timestamp.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
          if (message.isUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blue,
              child: Text(
                widget.user['name'][0],
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String sender;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    required this.sender,
  });
}
