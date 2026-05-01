class MyApp {
  final int? id;
  final String name;
  final String packageId;
  final int? googleGroupId;
  final String status;
  final String? testingStartDate;

  MyApp({
    this.id,
    required this.name,
    required this.packageId,
    this.googleGroupId,
    this.status = 'pending',
    this.testingStartDate,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'package_id': packageId,
      'google_group_id': googleGroupId,
      'status': status,
      'testing_start_date': testingStartDate,
    };
  }

  factory MyApp.fromMap(Map<String, dynamic> map) {
    return MyApp(
      id: map['id'],
      name: map['name'],
      packageId: map['package_id'],
      googleGroupId: map['google_group_id'],
      status: map['status'],
      testingStartDate: map['testing_start_date'],
    );
  }

  MyApp copyWith({
    int? id,
    String? name,
    String? packageId,
    int? googleGroupId,
    String? status,
    String? testingStartDate,
  }) {
    return MyApp(
      id: id ?? this.id,
      name: name ?? this.name,
      packageId: packageId ?? this.packageId,
      googleGroupId: googleGroupId ?? this.googleGroupId,
      status: status ?? this.status,
      testingStartDate: testingStartDate ?? this.testingStartDate,
    );
  }
}
