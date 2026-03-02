import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {},
            child: Text('Clear all', style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w800, fontSize: 13)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        children: [
          _buildDateHeader('TODAY'),
          _buildNotificationItem(
            icon: Icons.assignment_turned_in_rounded,
            iconColor: AppTheme.primaryBlue,
            title: 'Application Status',
            subtitle: 'Your application for Senior Product Designer at TechNova has been viewed.',
            time: '2h ago',
            isRead: false,
          ),
          _buildNotificationItem(
            icon: Icons.work_rounded,
            iconColor: AppTheme.accentEmerald,
            title: 'New Job Match',
            subtitle: '3 new jobs matching your \'Product Designer\' search are available.',
            time: '5h ago',
            isRead: false,
            hasAction: true,
          ),
          const SizedBox(height: 16),
          _buildDateHeader('YESTERDAY'),
          _buildNotificationItem(
            icon: Icons.chat_bubble_rounded,
            iconColor: AppTheme.accentAmber,
            title: 'Recruiter Message',
            subtitle: 'A recruiter from GlobalReach sent you a message regarding your portfolio.',
            time: 'Yesterday',
            isRead: true,
          ),
          _buildNotificationItem(
            icon: Icons.verified_user_rounded,
            iconColor: AppTheme.accentIndigo,
            title: 'Profile Verified',
            subtitle: 'Congratulations! Your profile has been verified. You\'re now a top-tier candidate.',
            time: '2d ago',
            isRead: true,
          ),
        ],
      ),
    );
  }

  Widget _buildDateHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, top: 16, bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          color: AppTheme.neutralLightGray,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String time,
    bool isRead = false,
    bool hasAction = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isRead ? Colors.white : AppTheme.primaryBlue.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: isRead ? AppTheme.borderSubtle.withValues(alpha: 0.5) : AppTheme.primaryBlue.withValues(alpha: 0.1)),
        boxShadow: isRead ? [] : [
           BoxShadow(
             color: AppTheme.primaryBlue.withValues(alpha: 0.03),
             blurRadius: 10,
             offset: const Offset(0, 4),
           ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: iconColor),
              ),
              if (!isRead)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2.5),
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
                    Text(title, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppTheme.neutralDark, letterSpacing: -0.2)),
                    Text(time, style: TextStyle(fontSize: 11, color: AppTheme.neutralLightGray, fontWeight: FontWeight.w500)),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: isRead ? AppTheme.neutralGray : AppTheme.neutralDark.withOpacity(0.7),
                    height: 1.5,
                    fontWeight: isRead ? FontWeight.w400 : FontWeight.w500,
                  ),
                ),
                if (hasAction)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        minimumSize: const Size(120, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        elevation: 10,
                        shadowColor: AppTheme.primaryBlue.withOpacity(0.3),
                      ),
                      child: const Text('Check Status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
