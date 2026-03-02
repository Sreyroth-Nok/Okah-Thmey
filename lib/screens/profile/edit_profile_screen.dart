import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/services/auth_service.dart';
import 'package:okah_thmey/utils/alert_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _roleController;
  late TextEditingController _locationController;
  final _bioController = TextEditingController(text: 'Setting up my profile on Okah Thmey!');

  @override
  void initState() {
    super.initState();
    final user = AuthService.currentUser;
    _nameController = TextEditingController(text: user?.name ?? '');
    _roleController = TextEditingController(text: user?.headline ?? '');
    _locationController = TextEditingController(text: user?.location ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _locationController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _saveProfile() async {
    await AuthService.updateCurrentUser(
      name: _nameController.text,
      headline: _roleController.text,
      location: _locationController.text,
    );
    
    if (mounted) {
      AlertService.showSuccess(context, 'Profile updated successfully!');
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        title: const Text('Edit Profile'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: AppTheme.neutralGray, fontWeight: FontWeight.w700)),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: TextButton(
                onPressed: _saveProfile,
                child: const Text('Save', style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w900, fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header
            Center(
              child: Column(
                children: [
                   Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: AppTheme.primaryBlue.withOpacity(0.2), width: 2),
                        ),
                        child: const CircleAvatar(
                          radius: 50,
                          backgroundImage: NetworkImage('https://via.placeholder.com/150'),
                        ),
                      ),
                      Positioned(
                        bottom: 4, 
                        right: 4, 
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: AppTheme.primaryBlue,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
                            ],
                          ),
                          child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(AuthService.currentUser?.name ?? 'Guest User', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.neutralDark, letterSpacing: -0.5)),
                  Text(AuthService.currentUser?.headline ?? 'Professional Title', style: const TextStyle(color: AppTheme.neutralGray, fontSize: 13, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionTitle('PERSONAL INFORMATION'),
            _buildLabel('Full Name'),
            TextField(controller: _nameController, decoration: const InputDecoration(fillColor: AppTheme.backgroundWhite)),
            const SizedBox(height: 16),
            _buildLabel('Professional Title'),
            TextField(controller: _roleController, decoration: const InputDecoration(fillColor: AppTheme.backgroundWhite)),
            const SizedBox(height: 16),
            _buildLabel('Location'),
            TextField(controller: _locationController, decoration: const InputDecoration(fillColor: AppTheme.backgroundWhite, prefixIcon: Icon(Icons.location_on_outlined, size: 20))),
            const SizedBox(height: 16),
            _buildLabel('Bio'),
            TextField(controller: _bioController, maxLines: 4, decoration: const InputDecoration(fillColor: AppTheme.backgroundWhite)),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle('EXPERIENCE'),
                 TextButton.icon(
                  onPressed: () {}, 
                  icon: const Icon(Icons.add, size: 16, color: AppTheme.primaryBlue), 
                  label: const Text('Add New', style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold, fontSize: 12))
                ),
              ],
            ),
            _buildExperienceCard('Stripe', 'Lead Designer', 'March 2021', 'Present'),
            _buildExperienceCard('Airbnb', 'Senior Designer', 'Jan 2018', 'Feb 2021'),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(Icons.person_outline, color: AppTheme.primaryBlue, size: 20),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.textLightGray, letterSpacing: 1.0)),
        ],
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textGray)),
    );
  }

  Widget _buildExperienceCard(String company, String role, String start, String end) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildLabel('Company'),
          TextField(controller: TextEditingController(text: company), decoration: const InputDecoration(fillColor: AppTheme.backgroundWhite)),
          const SizedBox(height: 12),
          _buildLabel('Role'),
          TextField(controller: TextEditingController(text: role), decoration: const InputDecoration(fillColor: AppTheme.backgroundWhite)),
          const SizedBox(height: 12),
           Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('Start Date'),
                    TextField(controller: TextEditingController(text: start), decoration: const InputDecoration(fillColor: AppTheme.backgroundWhite, suffixIcon: Icon(Icons.calendar_today, size: 16))),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLabel('End Date'),
                    TextField(controller: TextEditingController(text: end), decoration: const InputDecoration(fillColor: AppTheme.backgroundWhite, suffixIcon: Icon(Icons.calendar_today, size: 16))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Center(child: TextButton(onPressed: () {}, child: const Text('Remove Experience', style: TextStyle(color: Colors.red, fontSize: 12)))),
        ],
      ),
    );
  }
}
