class Group {
  final int id;
  final String name;
  final List<int> memberIds;

  Group({required this.id, required this.name, required this.memberIds});

  factory Group.fromJson(Map<String, dynamic> json) {
    return Group(
      id: json['id'],
      name: json['name'],
      memberIds: List<int>.from(json['member_ids']),
    );
  }
}
