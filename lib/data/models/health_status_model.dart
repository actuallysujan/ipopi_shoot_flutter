import 'package:equatable/equatable.dart';

class HealthStatusModel extends Equatable {
  final bool success;
  final String status;
  final String database;
  final DateTime? timestamp;

  const HealthStatusModel({
    required this.success,
    required this.status,
    required this.database,
    this.timestamp,
  });

  bool get isHealthy =>
      success && status == 'ok' && database == 'connected';

  factory HealthStatusModel.fromJson(Map<String, dynamic> json) {
    return HealthStatusModel(
      success: json['success'] == true,
      status: json['status']?.toString() ?? 'unknown',
      database: json['database']?.toString() ?? 'unknown',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString())
          : null,
    );
  }

  @override
  List<Object?> get props => [success, status, database, timestamp];
}
