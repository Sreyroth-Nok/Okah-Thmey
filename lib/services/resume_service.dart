import 'package:okah_thmey/models/resume_model.dart';
import 'package:okah_thmey/services/auth_service.dart';

class ResumeService {
  static final List<Resume> _resumes = [];

  static Future<List<Resume>> getResumes() async {
    await Future.delayed(const Duration(milliseconds: 500));
    final userId = AuthService.currentUser?.id ?? 0;
    return _resumes.where((resume) => resume.userId == userId).toList();
  }

  static Future<Resume?> getResumeById(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _resumes.firstWhere((resume) => resume.id == id);
    } catch (e) {
      return null;
    }
  }

  static Future<Resume?> getDefaultResume() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final userId = AuthService.currentUser?.id ?? 0;
    try {
      return _resumes.firstWhere((resume) => resume.userId == userId);
    } catch (e) {
      return null;
    }
  }

  static Future<Resume?> createResume({
    required String skills,
    required String education,
    required String experience,
    String filePath = '',
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    
    final userId = AuthService.currentUser?.id ?? 0;
    
    final resume = Resume(
      id: _resumes.length + 1,
      userId: userId,
      skills: skills,
      education: education,
      experience: experience,
      filePath: filePath,
    );
    
    _resumes.add(resume);
    return resume;
  }

  static Future<bool> updateResume({
    required int id,
    required String skills,
    required String education,
    required String experience,
    String filePath = '',
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final index = _resumes.indexWhere((resume) => resume.id == id);
    if (index != -1) {
      final resume = _resumes[index];
      _resumes[index] = Resume(
        id: resume.id,
        userId: resume.userId,
        skills: skills,
        education: education,
        experience: experience,
        filePath: filePath.isNotEmpty ? filePath : resume.filePath,
      );
      return true;
    }
    return false;
  }

  static Future<bool> deleteResume(int id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final index = _resumes.indexWhere((resume) => resume.id == id);
    if (index != -1) {
      _resumes.removeAt(index);
      return true;
    }
    return false;
  }
}
