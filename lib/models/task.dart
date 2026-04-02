class Task {
  int id;
  String title;
  String description;
  List<String> tags;
  int nbhours;
  int difficulty;
  bool isExported;
  String owner;
  List<String> sharedWith;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.tags,
    required this.nbhours,
    required this.difficulty,
    this.isExported = false,
    this.owner = '',
    this.sharedWith = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'tags': tags.join(','),
      'nbhours': nbhours,
      'difficulty': difficulty,
      'owner': owner,
      'shared_with': sharedWith.join(','),
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'] ?? '',
      tags: map['tags'] != null && map['tags'].toString().isNotEmpty ? map['tags'].toString().split(',') : [],
      nbhours: map['nbhours'] ?? 0,
      difficulty: map['difficulty'] ?? 0,
      isExported: true,
      owner: map['owner'] ?? '',
      sharedWith: map['shared_with'] != null && map['shared_with'].toString().isNotEmpty
          ? map['shared_with'].toString().split(',')
          : [],
    );
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'],
      title: json['title'],
      description: json['description'] ?? '',
      tags: json['tags'] != null ? List<String>.from(json['tags']) : [],
      nbhours: json['nbhours'] ?? 0,
      difficulty: json['difficulty'] ?? 0,
      isExported: false,
      owner: json['owner'] ?? '',
      sharedWith: json['shared_with'] != null ? List<String>.from(json['shared_with']) : [],
    );
  }
}