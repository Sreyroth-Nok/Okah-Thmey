class Job {
  final int id;
  final int companyId;
  final String title;
  final String description;
  final double salary;
  final String location;
  final int categoryId;
  final String status;
  final DateTime createdAt;

  Job({
    required this.id,
    required this.companyId,
    required this.title,
    required this.description,
    required this.salary,
    required this.location,
    required this.categoryId,
    required this.status,
    required this.createdAt,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'],
      companyId: json['company_id'],
      title: json['title'],
      description: json['description'],
      salary: double.parse(json['salary']),
      location: json['location'],
      categoryId: json['category_id'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'company_id': companyId,
      'title': title,
      'description': description,
      'salary': salary.toString(),
      'location': location,
      'category_id': categoryId,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
