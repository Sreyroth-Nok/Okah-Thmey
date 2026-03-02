import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/screens/jobs/filter_screen.dart';
import 'package:okah_thmey/screens/jobs/job_detail_screen.dart';
import 'package:okah_thmey/screens/jobs/saved_jobs_screen.dart';
import 'package:okah_thmey/screens/notifications/notifications_screen.dart';
import 'package:okah_thmey/screens/profile/profile_screen.dart';
import 'package:okah_thmey/screens/profile/upload_resume_screen.dart';
import 'package:okah_thmey/models/category_model.dart';
import 'package:okah_thmey/models/job_model.dart';
import 'package:okah_thmey/services/firebase_job_service.dart';
import 'package:okah_thmey/services/translation_service.dart';

class DiscoveryScreen extends StatefulWidget {
  const DiscoveryScreen({super.key});

  @override
  State<DiscoveryScreen> createState() => _DiscoveryScreenState();
}

class _DiscoveryScreenState extends State<DiscoveryScreen> {
  List<Job> _jobs = [];
  List<Job> _searchResults = [];
  List<Category> _categories = [];
  String? _selectedCategoryId; // null = All Jobs
  bool _isLoading = true;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadJobs() async {
    final jobs = await FirebaseJobService.getJobs();
    final categories = await FirebaseJobService.getCategories();
    if (mounted) {
      setState(() {
        _jobs = jobs;
        _categories = categories;
        _isLoading = false;
      });
    }
  }

  void _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }
    
    setState(() => _isSearching = true);
    
    final results = await FirebaseJobService.searchJobs(query);
    
    if (mounted) {
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    }
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchResults = [];
      _isSearching = false;
    });
  }

  List<Job> get _filteredJobs {
    // If there's a search query, return search results
    if (_searchController.text.trim().isNotEmpty) {
      return _searchResults;
    }
    // Otherwise filter by category
    if (_selectedCategoryId == null) return _jobs;
    return _jobs.where((job) => job.categoryId == _selectedCategoryId).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      body: SafeArea(
        child: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 32),
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Discovery', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppTheme.neutralDark, letterSpacing: -1.0)),
                          Text('Find your career path', style: TextStyle(color: AppTheme.neutralGray, fontSize: 16, fontWeight: FontWeight.w500)),
                        ],
                      ),
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.neutralDark.withValues(alpha: 0.04),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: IconButton(
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsScreen()));
                          },
                          icon: const Icon(Icons.notifications_none_rounded, color: AppTheme.neutralDark, size: 28),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Search Bar
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.neutralDark.withOpacity(0.04),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: _performSearch,
                            decoration: InputDecoration(
                              hintText: TranslationService.translate('searchHint'),
                              prefixIcon: const Padding(
                                padding: EdgeInsets.only(left: 8.0),
                                child: Icon(Icons.search_rounded, color: AppTheme.neutralGray, size: 28),
                              ),
                              suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear_rounded, color: AppTheme.neutralGray),
                                    onPressed: _clearSearch,
                                  )
                                : null,
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const FilterScreen()),
                          );
                        },
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primaryBlue.withOpacity(0.3),
                                blurRadius: 15,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.tune_rounded, color: Colors.white, size: 28),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildChip('All Jobs', _selectedCategoryId == null, null),
                        ..._categories.map((cat) => _buildChip(cat.name, _selectedCategoryId == cat.id, cat.id)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Recommendation Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(TranslationService.translate('recentJobs').toUpperCase(), 
                        style: const TextStyle(
                          fontSize: 12, 
                          fontWeight: FontWeight.w900, 
                          color: AppTheme.neutralLightGray, 
                          letterSpacing: 1.5,
                        )
                      ),
                      TextButton(
                        onPressed: () {}, 
                        child: Row(
                          children: [
                            Text(TranslationService.translate('viewAll'), style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.w800)),
                            const Icon(Icons.chevron_right_rounded, color: AppTheme.primaryBlue, size: 20),
                          ],
                        )
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Job Cards
                  if (_isSearching)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20.0),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_filteredJobs.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40.0),
                        child: Column(
                          children: [
                            Icon(Icons.search_off_rounded, size: 64, color: AppTheme.neutralLightGray),
                            const SizedBox(height: 16),
                            Text(
                              _searchController.text.isNotEmpty 
                                ? 'No jobs found for "${_searchController.text}"'
                                : 'No jobs available',
                              style: const TextStyle(
                                fontSize: 16,
                                color: AppTheme.neutralGray,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._filteredJobs.map((job) => _buildJobCard(job: job)),
                ],
              ),
            ),
      ),
    );
  }

  Widget _buildChip(String label, bool isSelected, String? categoryId) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) {
          setState(() {
            _selectedCategoryId = categoryId;
          });
        },
        backgroundColor: Colors.white,
        selectedColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
        labelStyle: TextStyle(
          color: isSelected ? AppTheme.primaryBlue : AppTheme.neutralGray,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
          fontSize: 14,
        ),
        checkmarkColor: AppTheme.primaryBlue,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isSelected ? AppTheme.primaryBlue : AppTheme.borderSubtle,
            width: 1.5,
          ),
        ),
        elevation: 0,
        pressElevation: 0,
      ),
    );
  }

  Widget _buildJobCard({required Job job, bool isApplied = false}) {
    final title = job.title;
    
    // Format salary range - FIX: properly escape dollar sign
    String salary;
    if (job.salaryMin != null && job.salaryMax != null && job.salaryMin! > 0 && job.salaryMax! > 0) {
      salary = '\$${(job.salaryMin! / 1000).toStringAsFixed(0)}k - \$${(job.salaryMax! / 1000).toStringAsFixed(0)}k';
    } else {
      salary = 'Negotiable';
    }
    final logoColor = job.categoryId == '1' ? Colors.blue : job.categoryId == '2' ? Colors.orange : Colors.purple;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => JobDetailScreen(job: job)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppTheme.neutralDark.withValues(alpha: 0.04),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
          border: Border.all(color: AppTheme.borderSubtle.withValues(alpha: 0.5)),
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: 'logo-$title',
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: logoColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(Icons.business_rounded, color: logoColor, size: 32),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                           Container(
                             padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                             decoration: BoxDecoration(
                               color: AppTheme.accentAmber.withValues(alpha: 0.1),
                               borderRadius: BorderRadius.circular(8),
                             ),
                             child: const Text('New', style: TextStyle(color: AppTheme.accentAmber, fontSize: 11, fontWeight: FontWeight.w900)),
                           ),
                           const Icon(Icons.bookmark_border_rounded, color: AppTheme.neutralLightGray, size: 24),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppTheme.neutralDark, letterSpacing: -0.5)),
                      const SizedBox(height: 4),
                      Text('Tech Solutions • ${job.location}', style: const TextStyle(color: AppTheme.neutralGray, fontSize: 13, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Salary', style: TextStyle(color: AppTheme.neutralGray, fontSize: 11, fontWeight: FontWeight.w600)),
                      Text(salary, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppTheme.neutralDark)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 100,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => JobDetailScreen(job: job)),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isApplied ? AppTheme.borderSubtle : AppTheme.primaryBlue,
                      foregroundColor: isApplied ? AppTheme.neutralGray : Colors.white,
                      minimumSize: const Size(100, 40),
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      isApplied ? TranslationService.translate('appliedOn') : TranslationService.translate('applyNow'), 
                      style: const TextStyle(fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

}
