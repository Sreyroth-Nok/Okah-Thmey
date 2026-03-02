import 'package:flutter/material.dart';

import 'package:okah_thmey/theme/app_theme.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        title: const Text('Messages'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.search_rounded, color: AppTheme.neutralDark),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildMessageItem(
            name: 'Sarah Wilson',
            company: 'Google',
            lastMessage: 'We would like to invite you for...',
            time: '2m ago',
            isUnread: true,
            color: Colors.red,
          ),
          _buildMessageItem(
            name: 'James Chen',
            company: 'Airbnb',
            lastMessage: 'The interview is scheduled for tomorrow.',
            time: '1h ago',
            isUnread: true,
            color: Colors.pink,
          ),
          _buildMessageItem(
            name: 'Alex Rivera',
            company: 'Spotify',
            lastMessage: 'Thank you for your application!',
            time: 'Yesterday',
            isUnread: false,
            color: Colors.green,
          ),
          _buildMessageItem(
            name: 'Emily Blunt',
            company: 'Microsoft',
            lastMessage: 'Your resume has been reviewed.',
            time: '2 days ago',
            isUnread: false,
            color: Colors.blue,
          ),
        ],
      ),
    );
  }

  Widget _buildMessageItem({
    required String name,
    required String company,
    required String lastMessage,
    required String time,
    required bool isUnread,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderSubtle.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.neutralDark.withOpacity(0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    name[0],
                    style: TextStyle(
                      color: color,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              if (isUnread)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.neutralDark,
                        letterSpacing: -0.2,
                      ),
                    ),
                    Text(
                      time,
                      style: TextStyle(
                        fontSize: 12,
                        color: isUnread ? AppTheme.primaryBlue : AppTheme.neutralLightGray,
                        fontWeight: isUnread ? FontWeight.w800 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  company,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.neutralGray,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  lastMessage,
                  style: TextStyle(
                    fontSize: 13,
                    color: isUnread ? AppTheme.neutralDark : AppTheme.neutralGray,
                    fontWeight: isUnread ? FontWeight.w600 : FontWeight.w400,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
