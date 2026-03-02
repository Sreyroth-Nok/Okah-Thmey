import 'package:okah_thmey/models/job_model.dart';
import 'package:okah_thmey/models/company_model.dart';
import 'package:okah_thmey/models/category_model.dart';

class JobService {
  static final List<Job> _mockJobs = [
    Job(
      id: 1,
      companyId: 1,
      title: 'Flutter Developer',
      description: 'We are looking for a skilled Flutter developer to join our team.',
      salary: 5000.0,
      location: 'Phnom Penh',
      categoryId: 1,
      status: 'active',
      createdAt: DateTime.now(),
    ),
    Job(
      id: 2,
      companyId: 2,
      title: 'Software Engineer',
      description: 'Seeking an experienced software engineer to develop web applications.',
      salary: 6000.0,
      location: 'Siem Reap',
      categoryId: 1,
      status: 'active',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Job(
      id: 3,
      companyId: 1,
      title: 'UI/UX Designer',
      description: 'We need a creative UI/UX designer to design our mobile app.',
      salary: 4500.0,
      location: 'Phnom Penh',
      categoryId: 2,
      status: 'active',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];

  static final List<Company> _mockCompanies = [
    Company(
      id: 1,
      employerId: 1,
      name: 'Tech Solutions',
      description: 'Leading tech company in Cambodia.',
      location: 'Phnom Penh',
      website: 'www.techsolutions.com',
    ),
    Company(
      id: 2,
      employerId: 2,
      name: 'Digital Agency',
      description: 'Creative digital agency specializing in web and mobile.',
      location: 'Siem Reap',
      website: 'www.digitalagency.com',
    ),
  ];

  static final List<Category> _mockCategories = [
    Category(id: 1, name: 'Technology'),
    Category(id: 2, name: 'Design'),
    Category(id: 3, name: 'Marketing'),
    Category(id: 4, name: 'Finance'),
  ];

  static Future<List<Job>> getJobs() async {
    await Future.delayed(const Duration(seconds: 1));
    return _mockJobs;
  }

  static Future<List<Company>> getCompanies() async {
    await Future.delayed(const Duration(seconds: 1));
    return _mockCompanies;
  }

  static Future<List<Category>> getCategories() async {
    await Future.delayed(const Duration(seconds: 1));
    return _mockCategories;
  }

  static Future<Job?> getJobById(int id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockJobs.firstWhere((job) => job.id == id);
  }

  static Future<Company?> getCompanyById(int id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockCompanies.firstWhere((company) => company.id == id);
  }
}
