import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/screens/home/home_screen.dart';
import 'package:okah_thmey/models/job_model.dart';

class SuccessScreen extends StatelessWidget {
  final Job? job;
  const SuccessScreen({super.key, this.job});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom - 48
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
              const Spacer(flex: 2),
              // Success Icon
              Center(
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: AppTheme.accentEmerald.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_rounded, color: AppTheme.accentEmerald, size: 80),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Application Sent!',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppTheme.neutralDark, letterSpacing: -1.0),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Your application for ${job?.title ?? 'Senior Product Designer'} has been successfully submitted.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.neutralGray, fontSize: 16, height: 1.5, fontWeight: FontWeight.w500),
                ),
              ),
              const Spacer(),
              // Info Card
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: AppTheme.borderSubtle.withOpacity(0.5)),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.neutralDark.withOpacity(0.04),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('WHAT HAPPENS NEXT?', 
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppTheme.neutralLightGray, letterSpacing: 1.5)
                    ),
                    SizedBox(height: 24),
                     _NextStepItem(
                      icon: Icons.mark_as_unread_rounded, 
                      title: 'Check your inbox', 
                      subtitle: 'You will receive an email confirmation shortly.'
                    ),
                    SizedBox(height: 20),
                    _NextStepItem(
                      icon: Icons.manage_search_rounded, 
                      title: 'Application Review', 
                      subtitle: 'The hiring team will review your portfolio.'
                    ),
                    SizedBox(height: 20),
                    _NextStepItem(
                      icon: Icons.notifications_active_rounded, 
                      title: 'Status Updates', 
                      subtitle: 'We\'ll notify you if you\'re selected.'
                    ),
                  ],
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                    (route) => false,
                  );
                },
                child: const Text('Explore More Jobs'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                   Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                    (route) => false,
                  );
                },
                child: Text('Back to Home', style: TextStyle(color: AppTheme.textGray, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 12),
               Text(
                  'Applied on October 24, 2023 • Ref: GS-98831',
                  style: TextStyle(fontSize: 12, color: AppTheme.textLightGray),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Want to stand out? ', style: TextStyle(fontSize: 12, color: AppTheme.textGray)),
                    Text('Complete your profile', style: TextStyle(fontSize: 12, color: AppTheme.primaryBlue, fontWeight: FontWeight.bold)),
                  ],
                ),
              const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NextStepItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _NextStepItem({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppTheme.primaryBlue, size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.textDark)),
              const SizedBox(height: 4),
              Text(subtitle, style: TextStyle(fontSize: 12, color: AppTheme.textGray, height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }
}
