class Bestie {
  final String id;
  final String name;
  final String color; // hex string e.g. #E85D75
  final String status;
  final String st; // period, ovy, good, etc.
  final bool on;

  Bestie({
    required this.id,
    required this.name,
    required this.color,
    required this.status,
    required this.st,
    required this.on,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'color': color,
    'status': status,
    'st': st,
    'on': on,
  };

  factory Bestie.fromJson(Map<String, dynamic> json) => Bestie(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    color: json['color'] ?? '#E85D75',
    status: json['status'] ?? '',
    st: json['st'] ?? 'good',
    on: json['on'] ?? true,
  );
}
