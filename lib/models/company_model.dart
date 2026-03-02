class Company {
  final int id;
  final int employerId;
  final String name;
  final String description;
  final String location;
  final String website;

  Company({
    required this.id,
    required this.employerId,
    required this.name,
    required this.description,
    required this.location,
    required this.website,
  });

  factory Company.fromJson(Map<String, dynamic> json) {
    return Company(
      id: json['id'],
      employerId: json['employer_id'],
      name: json['name'],
      description: json['description'],
      location: json['location'],
      website: json['website'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employer_id': employerId,
      'name': name,
      'description': description,
      'location': location,
      'website': website,
    };
  }
}
