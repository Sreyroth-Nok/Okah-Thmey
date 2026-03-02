import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';

class EmployerDashboardScreen extends StatelessWidget {
  const EmployerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome Back,',
                        style: TextStyle(
                          color: AppTheme.neutralGray,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Tech Solutions',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.neutralDark,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.borderSubtle),
                    ),
                    child: const Icon(Icons.notifications_none_rounded, color: AppTheme.neutralDark),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              
              // Stats Row
              Row(
                children: [
                  Expanded(child: _buildStatCard('Active Jobs', '12', Icons.work_outline_rounded, AppTheme.primaryBlue)),
                  const SizedBox(width: 16),
                  Expanded(child: _buildStatCard('Applicants', '48', Icons.people_outline_rounded, Colors.orange)),
                ],
              ),
              const SizedBox(height: 16),
              _buildStatCard('Profile Views', '1,240', Icons.visibility_outlined, Colors.purple, isFullWidth: true),
              
              const SizedBox(height: 40),
              const Text(
                'Recent Applicants',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.neutralDark,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 16),
              _buildApplicantCard('Sreyroth Nok', 'Frontend Developer', '2 hours ago'),
              _buildApplicantCard('Chandan Dara', 'UI/UX Designer', '5 hours ago'),
              _buildApplicantCard('Vannak Sophal', 'Flutter Developer', 'Yesterday'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color, {bool isFullWidth = false}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderSubtle.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.neutralDark.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppTheme.neutralDark,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.neutralGray,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplicantCard(String name, String role, String time) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderSubtle.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
            child: Text(name[0], style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.neutralDark)),
                Text(role, style: const TextStyle(color: AppTheme.neutralGray, fontSize: 13)),
              ],
            ),
          ),
          Text(time, style: const TextStyle(color: AppTheme.neutralLightGray, fontSize: 12)),
        ],
      ),
    );
  }
}
