import 'package:flutter/material.dart';
import 'package:okah_thmey/theme/app_theme.dart';
import 'package:okah_thmey/models/job_model.dart';
import 'package:okah_thmey/models/company_model.dart';
import 'package:okah_thmey/models/category_model.dart';
import 'package:okah_thmey/services/firebase_job_service.dart';
import 'package:okah_thmey/screens/jobs/job_detail_screen.dart';
import 'package:okah_thmey/utils/alert_service.dart';

class JobListingScreen extends StatefulWidget {
  const JobListingScreen({super.key});

  @override
  State<JobListingScreen> createState() => _JobListingScreenState();
}

class _JobListingScreenState extends State<JobListingScreen> {
  List<Job> _jobs = [];
  List<Company> _companies = [];
  List<Category> _categories = [];
  bool _isLoading = true;
  String? _selectedCategory;
  String? _selectedLocation;
  String? _selectedDate;
  String? _searchQuery;

  List<Job> get _filteredJobs {
    return _jobs.where((job) {
      final matchesSearch = _searchQuery?.isEmpty ?? true || 
          job.title.toLowerCase().contains(_searchQuery!.toLowerCase()) ||
          job.description.toLowerCase().contains(_searchQuery!.toLowerCase());
      return matchesSearch;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    try {
      final jobs = await FirebaseJobService.getJobs();
      final companies = await FirebaseJobService.getCompanies();
      final categories = await FirebaseJobService.getCategories();
      if (mounted) {
        setState(() {
          _jobs = jobs;
          _companies = companies;
          _categories = categories;
          _isLoading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _isLoading = false);
        AlertService.showError(context, 'Error loading jobs: ${error.toString()}');
      }
    }
  }

  String _getCompanyName(String companyId) {
    final company = _companies.firstWhere(
      (comp) => comp.id == companyId,
      orElse: () => Company(
        id: '',
        employerId: '',
        name: 'Unknown',
        description: '',
        location: '',
        website: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
    return company.name;
  }

  Widget _buildSlideShow() {
    return Container(
      height: 200,
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: PageView.builder(
        itemCount: 3,
        itemBuilder: (context, index) {
          final gradients = [
            [AppTheme.primaryBlue, AppTheme.accentIndigo],
            [AppTheme.accentIndigo, AppTheme.accentEmerald],
            [AppTheme.primaryBlue, AppTheme.accentAmber],
          ];
          return Container(
            margin: const EdgeInsets.only(right: 0),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradients[index],
              ),
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: gradients[index][0].withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -20,
                  top: -20,
                  child: Icon(Icons.rocket_launch_rounded, size: 120, color: Colors.white.withOpacity(0.1)),
                ),
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        index == 0
                            ? 'New Job\nOpportunities'
                            : index == 1
                                ? 'Career Growth\nAwaits'
                                : 'Find Your\nDream Job',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.1,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        index == 0
                            ? 'Discover 1000+ jobs'
                            : index == 1
                                ? 'Next level path'
                                : 'Explore now',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategories() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Job Categories',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppTheme.neutralDark,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 44,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = _selectedCategory == category.name;
                return Container(
                  margin: const EdgeInsets.only(right: 12),
                  child: FilterChip(
                    label: Text(category.name),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = selected ? category.name : null;
                      });
                    },
                    showCheckmark: false,
                    selectedColor: AppTheme.primaryBlue,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.neutralGray,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? AppTheme.primaryBlue : AppTheme.borderSubtle.withOpacity(0.5),
                        width: 1.5,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          const Text(
            'Filters',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppTheme.neutralDark,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.borderSubtle.withOpacity(0.5)),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.neutralDark.withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedLocation,
                      hint: const Text('Location', style: TextStyle(fontWeight: FontWeight.w500)),
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.neutralGray),
                      items: const [
                        DropdownMenuItem(value: 'Phnom Penh', child: Text('Phnom Penh')),
                        DropdownMenuItem(value: 'Siem Reap', child: Text('Siem Reap')),
                        DropdownMenuItem(value: 'Battambang', child: Text('Battambang')),
                      ],
                      onChanged: (value) => setState(() => _selectedLocation = value),
                      style: const TextStyle(fontSize: 14, color: AppTheme.neutralDark, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.borderSubtle.withOpacity(0.5)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedDate,
                      hint: const Text('Posted', style: TextStyle(fontWeight: FontWeight.w500)),
                      isExpanded: true,
                      icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.neutralGray),
                      items: const [
                        DropdownMenuItem(value: '24h', child: Text('24 Hours')),
                        DropdownMenuItem(value: '7d', child: Text('7 Days')),
                        DropdownMenuItem(value: '30d', child: Text('30 Days')),
                      ],
                      onChanged: (value) => setState(() => _selectedDate = value),
                      style: const TextStyle(fontSize: 14, color: AppTheme.neutralDark, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildJobCard(Job job) {
    String title = job.title;
    // Use denormalized companyName from job, fallback to lookup
    String company = job.companyName ?? _getCompanyName(job.companyId);
    String location = job.location;
    // Format salary range
    String salary;
    if (job.salaryMin != null && job.salaryMax != null && job.salaryMin! > 0 && job.salaryMax! > 0) {
      salary = '\${(job.salaryMin! / 1000).toStringAsFixed(0)}k - \${(job.salaryMax! / 1000).toStringAsFixed(0)}k';
    } else {
      salary = 'Negotiable';
    }
    Color logoColor = AppTheme.primaryBlue;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: InkWell(
        onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => JobDetailScreen(job: job)),
            );
          },
          borderRadius: BorderRadius.circular(28),
          child: Container(
             padding: const EdgeInsets.all(24),
             decoration: BoxDecoration(
               color: Colors.white,
               borderRadius: BorderRadius.circular(28),
               border: Border.all(color: AppTheme.borderSubtle.withOpacity(0.5)),
               boxShadow: [
                 BoxShadow(
                   color: AppTheme.neutralDark.withOpacity(0.04),
                   blurRadius: 20,
                   offset: const Offset(0, 8),
                 ),
               ],
             ),
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                 Row(
                   children: [
                     Hero(
                       tag: 'logo-$title',
                       child: Container(
                         width: 52,
                         height: 52,
                         decoration: BoxDecoration(
                           color: logoColor.withOpacity(0.1),
                           borderRadius: BorderRadius.circular(16),
                         ),
                         child: Icon(Icons.business_rounded, color: logoColor, size: 28),
                       ),
                     ),
                     const SizedBox(width: 16),
                     Expanded(
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Text(title, 
                             style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppTheme.neutralDark, letterSpacing: -0.2),
                             maxLines: 1,
                             overflow: TextOverflow.ellipsis,
                           ),
                           const SizedBox(height: 4),
                           Text(company, 
                             style: const TextStyle(fontSize: 14, color: AppTheme.neutralGray, fontWeight: FontWeight.w500),
                           ),
                         ],
                       ),
                     ),
                     Icon(Icons.bookmark_border_rounded, color: AppTheme.neutralLightGray.withOpacity(0.5)),
                   ],
                 ),
                 const SizedBox(height: 20),
                 Row(
                   children: [
                     Icon(Icons.location_on_rounded, size: 14, color: AppTheme.primaryBlue.withOpacity(0.5)),
                     const SizedBox(width: 4),
                     Text(location, style: const TextStyle(fontSize: 13, color: AppTheme.neutralGray, fontWeight: FontWeight.w500)),
                     const Spacer(),
                     Text(salary, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppTheme.primaryBlue)),
                     Text(' /mo', style: TextStyle(fontSize: 12, color: AppTheme.neutralLightGray, fontWeight: FontWeight.w500)),
                   ],
                 ),
               ],
             ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      body: Container(
        color: AppTheme.backgroundWhite,
        child: ListView(
          shrinkWrap: true,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.transparent,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Browse Opportunities',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.neutralDark,
                      letterSpacing: -1.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Find the perfect role that matches your skills.',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.neutralGray,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search jobs, companies...',
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primaryBlue),
                      suffixIcon: Container(
                         margin: const EdgeInsets.all(8),
                         decoration: BoxDecoration(
                           color: AppTheme.primaryBlue,
                           borderRadius: BorderRadius.circular(12),
                         ),
                         child: const Icon(Icons.tune_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _buildSlideShow(),
            _buildCategories(),
            _buildFilters(),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Latest Jobs',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.neutralDark,
                      letterSpacing: -0.5,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {},
                    icon: const Text('View All', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                    label: const Icon(Icons.chevron_right_rounded, size: 18),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _isLoading
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: _filteredJobs.map((job) => _buildJobCard(job)).toList(),
                    ),
                  ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
