class Resume {
  final int id;
  final int userId;
  final String skills;
  final String education;
  final String experience;
  final String filePath;

  Resume({
    required this.id,
    required this.userId,
    required this.skills,
    required this.education,
    required this.experience,
    required this.filePath,
  });

  factory Resume.fromJson(Map<String, dynamic> json) {
    return Resume(
      id: json['id'],
      userId: json['user_id'],
      skills: json['skills'],
      education: json['education'],
      experience: json['experience'],
      filePath: json['file_path'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'skills': skills,
      'education': education,
      'experience': experience,
      'file_path': filePath,
    };
  }
}
