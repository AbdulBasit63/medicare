class MedicineEntity {
  /// Unique id. Assigned by the data source when a medicine is added
  /// (this will become the Firestore document id in Lab 14).
  final String id;
  final String name;
  final String dose;
  final String type;
  final String time;
  final String instructions;
  final int stock;
  final bool isTaken;

  const MedicineEntity({
    this.id = '',
    required this.name,
    required this.dose,
    required this.type,
    required this.time,
    this.instructions = '',
    this.stock = 30,
    this.isTaken = false,
  });

  /// Low stock means the user should see a refill reminder.
  bool get needsRefill => stock <= 10;

  /// Reminder time converted to minutes after midnight (used for sorting).
  int get minutesOfDay {
    final match = RegExp(r'(\d{1,2}):(\d{2})\s*([AaPp][Mm])?').firstMatch(time);
    if (match == null) return 0;
    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final suffix = match.group(3)?.toUpperCase();
    if (suffix == 'PM' && hour < 12) hour += 12;
    if (suffix == 'AM' && hour == 12) hour = 0;
    return hour * 60 + minute;
  }

  factory MedicineEntity.fromJson(Map<String, dynamic> json) => MedicineEntity(
    id: json['id'] as String,
    name: json['name'] as String,
    dose: json['dose'] as String,
    type: json['type'] as String,
    time: json['time'] as String,
    instructions: json['instructions'] as String? ?? '',
    stock: json['stock'] as int? ?? 30,
    isTaken: json['isTaken'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'dose': dose,
    'type': type,
    'time': time,
    'instructions': instructions,
    'stock': stock,
    'isTaken': isTaken,
  };

  MedicineEntity copyWith({
    String? id,
    String? name,
    String? dose,
    String? type,
    String? time,
    String? instructions,
    int? stock,
    bool? isTaken,
  }) => MedicineEntity(
    id: id ?? this.id,
    name: name ?? this.name,
    dose: dose ?? this.dose,
    type: type ?? this.type,
    time: time ?? this.time,
    instructions: instructions ?? this.instructions,
    stock: stock ?? this.stock,
    isTaken: isTaken ?? this.isTaken,
  );
}
