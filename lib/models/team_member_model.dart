class TeamMemberModel {
  final String id;
  final String name;
  final String designation;
  final String subject;
  final String experience;
  final String qualification;
  final String bio;
  final String? avatarUrl;
  final List<String> expertiseTags;
  final double rating;
  final int studentsMentored;

  const TeamMemberModel({
    required this.id,
    required this.name,
    required this.designation,
    required this.subject,
    required this.experience,
    required this.qualification,
    required this.bio,
    this.avatarUrl,
    this.expertiseTags = const [],
    this.rating = 0,
    this.studentsMentored = 0,
  });

  factory TeamMemberModel.fromJson(Map<String, dynamic> json) {
    return TeamMemberModel(
      id: json['id'] as String? ?? '',
      // A faculty member the server did not describe gets no invented name,
      // designation, experience or qualification. These are claims about a
      // real person.
      name: json['name'] as String? ?? '',
      designation: json['designation'] as String? ?? '',
      subject: json['subject'] as String? ?? '',
      experience: json['experience'] as String? ?? '',
      qualification: json['qualification'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      expertiseTags: (json['expertiseTags'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      studentsMentored: (json['studentsMentored'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'designation': designation,
    'subject': subject,
    'experience': experience,
    'qualification': qualification,
    'bio': bio,
    'avatarUrl': avatarUrl,
    'expertiseTags': expertiseTags,
    'rating': rating,
    'studentsMentored': studentsMentored,
  };
}
