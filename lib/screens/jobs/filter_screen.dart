import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  double _salaryRange = 80000;
  final List<String> _selectedJobTypes = ['Full-time'];
  final List<String> _selectedExperience = ['Mid Level (2-5 years)'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        title: const Text('Filter Jobs'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppTheme.neutralDark),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: Text('Reset', style: TextStyle(color: AppTheme.neutralGray, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('Keyword'),
            TextField(
              decoration: InputDecoration(
                hintText: 'e.g. Product Designer',
                prefixIcon: const Icon(Icons.search, color: AppTheme.textGray),
                fillColor: AppTheme.backgroundWhite,
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('Location'),
            TextField(
              decoration: InputDecoration(
                hintText: 'e.g. San Francisco, CA',
                prefixIcon: const Icon(Icons.location_on_outlined, color: AppTheme.textGray),
                fillColor: AppTheme.backgroundWhite,
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('Job Type'),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildFilterChip('Full-time', _selectedJobTypes),
                _buildFilterChip('Contract', _selectedJobTypes),
                _buildFilterChip('Remote', _selectedJobTypes),
                _buildFilterChip('Freelance', _selectedJobTypes),
                _buildFilterChip('Internship', _selectedJobTypes),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle('Salary Range'),
                Text('\$80k - \$${(_salaryRange / 1000).toInt()}k+', 
                  style: TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold)
                ),
              ],
            ),
            Slider(
              value: _salaryRange,
              min: 50000,
              max: 200000,
              activeColor: AppTheme.primaryBlue,
              inactiveColor: AppTheme.secondaryBlue,
              onChanged: (val) => setState(() => _salaryRange = val),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('\$50k', style: TextStyle(color: AppTheme.textLightGray, fontSize: 12)),
                Text('\$200k+', style: TextStyle(color: AppTheme.textLightGray, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 24),
            _buildSectionTitle('Experience Level'),
            _buildCheckboxItem('Entry Level (0-2 years)', _selectedExperience),
            _buildCheckboxItem('Mid Level (2-5 years)', _selectedExperience),
            _buildCheckboxItem('Senior Level (5-8 years)', _selectedExperience),
            _buildCheckboxItem('Director / Executive (8+ years)', _selectedExperience),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Show 124 Results'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
    );
  }

  Widget _buildFilterChip(String label, List<String> group) {
    bool isSelected = group.contains(label);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            group.remove(label);
          } else {
            group.add(label);
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryBlue : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isSelected ? AppTheme.primaryBlue : AppTheme.borderSubtle.withOpacity(0.5)),
          boxShadow: isSelected ? [
            BoxShadow(
              color: AppTheme.primaryBlue.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ] : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppTheme.neutralGray,
            fontWeight: FontWeight.w800,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildCheckboxItem(String label, List<String> group) {
    bool isSelected = group.contains(label);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          setState(() {
            if (isSelected) {
              group.remove(label);
            } else {
              group.add(label);
            }
          });
        },
        child: Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: isSelected,
                activeColor: AppTheme.primaryBlue,
                onChanged: (val) {
                  setState(() {
                    if (val!) {
                      group.add(label);
                    } else {
                      group.remove(label);
                    }
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(color: AppTheme.textGray, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
