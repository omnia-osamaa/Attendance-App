class Attendance {
  final int? id;
  final String name;
  final String date;
  final String remark;

  Attendance({
    this.id,
    required this.name,
    required this.date,
    required this.remark,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'date': date,
      'remark': remark,
    };
  }

  @override
  String toString() {
    return 'Attendance{id: $id, name: $name, date: $date, remark: $remark}';
  }

  factory Attendance.fromMap(Map<String, dynamic> map) {
    return Attendance(
      id: map['id'] as int?,
      name: map['name'] as String,
      date: map['date'] as String,
      remark: map['remark'] as String,
    );
  }
}
