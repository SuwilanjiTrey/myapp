// lib/services/mock_messaging.dart

import 'dart:math';

class Message {
  final String id;
  final String senderId;
  final String senderName;
  final String content;
  final DateTime timestamp;

  Message({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.timestamp,
  });
}

class Conversation {
  final String id;
  final String participantName;
  final String lastMessage;
  final DateTime lastMessageTime;
  final int unreadCount;

  Conversation({
    required this.id,
    required this.participantName,
    required this.lastMessage,
    required this.lastMessageTime,
    this.unreadCount = 0,
  });
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime timestamp;
  final String type; // 'offer', 'reminder', 'system', etc.

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
    required this.type,
  });
}

class MockMessaging {
  static final List<Conversation> _conversations = [
    Conversation(
      id: 'c1',
      participantName: 'Travel Guide Bot',
      lastMessage: 'Need any help planning your next trip?',
      lastMessageTime: DateTime.now().subtract(const Duration(hours: 2)),
      unreadCount: 2,
    ),
    Conversation(
      id: 'c2',
      participantName: 'Hotel Support',
      lastMessage: 'Your booking has been confirmed. Welcome!',
      lastMessageTime: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Conversation(
      id: 'c3',
      participantName: 'Safari Adventures',
      lastMessage: 'New package deals available for 2025!',
      lastMessageTime: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];

  static final List<AppNotification> _notifications = [
    AppNotification(
      id: 'n1',
      title: 'Special Offer!',
      body: '50% discount on selected hotels this weekend. Don\'t miss out on these amazing deals for your next getaway.',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      type: 'offer',
    ),
    AppNotification(
      id: 'n2',
      title: 'Flight Reminder',
      body: 'Your flight to Livingstone is in 3 days. Check-in online now to save time at the airport.',
      timestamp: DateTime.now().subtract(const Duration(days: 1)),
      type: 'reminder',
    ),
    AppNotification(
      id: 'n3',
      title: 'Booking Confirmed',
      body: 'Your stay at Grand Plaza has been successfully confirmed. We look forward to welcoming you.',
      timestamp: DateTime.now().subtract(const Duration(days: 2)),
      type: 'system',
    ),
    AppNotification(
      id: 'n4',
      title: 'New Destination Available',
      body: 'We\'ve just added a new collection of stunning villas in Bali. Explore them now!',
      timestamp: DateTime.now().subtract(const Duration(days: 5)),
      type: 'system',
    ),
  ];

  static Future<List<Conversation>> getConversations() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));
    // Return a copy to prevent external modification
    return List.from(_conversations);
  }

  static Future<List<AppNotification>> getNotifications() async {
    await Future.delayed(const Duration(milliseconds: 500));
    // Sort by timestamp, newest first
    final sortedNotifications = List<AppNotification>.from(_notifications);
    sortedNotifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sortedNotifications;
  }

  static Future<List<Message>> getMessagesForConversation(String conversationId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    // Mock some messages
    return [
      Message(id: 'm1', senderId: 'bot', senderName: 'Travel Guide Bot', content: 'Hello! How can I help you today?', timestamp: DateTime.now().subtract(const Duration(minutes: 10))),
      Message(id: 'm2', senderId: 'me', senderName: 'Me', content: 'I\'m looking for a beach resort.', timestamp: DateTime.now().subtract(const Duration(minutes: 8))),
      Message(id: 'm3', senderId: 'bot', senderName: 'Travel Guide Bot', content: 'Great! Do you have a specific location in mind?', timestamp: DateTime.now().subtract(const Duration(minutes: 5))),
      Message(id: 'm4', senderId: 'me', senderName: 'Me', content: 'Somewhere in the Maldives.', timestamp: DateTime.now().subtract(const Duration(minutes: 4))),
      Message(id: 'm5', senderId: 'bot', senderName: 'Travel Guide Bot', content: 'Need any help planning your next trip?', timestamp: DateTime.now().subtract(const Duration(minutes: 2))),
    ];
  }
}