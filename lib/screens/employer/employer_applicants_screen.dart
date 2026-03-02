import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/models/job_model.dart';
import 'package:okah_thmey/services/firebase_application_service.dart';

class EmployerApplicantsScreen extends StatefulWidget {
  final Job job;
  const EmployerApplicantsScreen({super.key, required this.job});

  @override
  State<EmployerApplicantsScreen> createState() => _EmployerApplicantsScreenState();
}

class _EmployerApplicantsScreenState extends State<EmployerApplicantsScreen> {
  bool _isLoading = true;
  List<dynamic> _applicants = [];

  @override
  void initState() {
    super.initState();
    _loadApplicants();
  }

  Future<void> _loadApplicants() async {
    try {
      final applicants = await FirebaseApplicationService.getJobApplicants(widget.job.id.toString());
      if (mounted) {
        setState(() {
          _applicants = applicants;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        title: Text('${widget.job.title} - Applicants'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _applicants.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text('No applicants yet', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: _applicants.length,
                  itemBuilder: (context, index) {
                    final applicant = _applicants[index];
                    return _buildApplicantItem(
                      'Applicant ${index + 1}',
                      'Applied Position',
                      'Status: ${applicant.status}',
                      Colors.green,
                    );
                  },
                ),
    );
  }

  Widget _buildApplicantItem(String name, String role, String match, Color matchColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTheme.borderSubtle.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.neutralDark.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
            child: Text(name[0], style: const TextStyle(color: AppTheme.primaryBlue, fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppTheme.neutralDark)),
                const SizedBox(height: 2),
                Text(role, style: const TextStyle(color: AppTheme.neutralGray, fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: matchColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    match,
                    style: TextStyle(color: matchColor, fontSize: 11, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.message_outlined, color: AppTheme.primaryBlue),
              ),
              IconButton(
                onPressed: () {},
                icon: const Icon(Icons.file_download_outlined, color: AppTheme.neutralGray),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
