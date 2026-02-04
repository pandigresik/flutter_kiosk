class Queue {
  final int id;
  final String number;
  final int serviceId;
  final int? counterId;
  final String status;
  final DateTime createdAt;
  final DateTime? calledAt;
  final DateTime? servedAt;
  final DateTime? completedAt;
  final String serviceName;
  final String? counterName;

  Queue({
    required this.id,
    required this.number,
    required this.serviceId,
    this.counterId,
    required this.status,
    required this.createdAt,
    this.calledAt,
    this.servedAt,
    this.completedAt,
    required this.serviceName,
    this.counterName,
  });

  factory Queue.fromJson(Map<String, dynamic> json) {
    return Queue(
      id: json['id'],
      number: json['number'],
      serviceId: json['service_id'],
      counterId: json['counter_id'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      calledAt: json['called_at'] != null ? DateTime.parse(json['called_at']) : null,
      servedAt: json['served_at'] != null ? DateTime.parse(json['served_at']) : null,
      completedAt: json['completed_at'] != null ? DateTime.parse(json['completed_at']) : null,
      serviceName: json['service_name'],
      counterName: json['counter_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'number': number,
      'service_id': serviceId,
      'counter_id': counterId,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'called_at': calledAt?.toIso8601String(),
      'served_at': servedAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'service_name': serviceName,
      'counter_name': counterName,
    };
  }
}