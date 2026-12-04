import 'animal_model.dart';

class OrderTrackingEvent {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final DateTime eventTime;

  const OrderTrackingEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.eventTime,
  });

  factory OrderTrackingEvent.fromMap(Map<String, dynamic> map) {
    return OrderTrackingEvent(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      isCompleted: map['is_completed'] == true,
      eventTime: DateTime.tryParse((map['event_time'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}

class OrderReport {
  final String id;
  final String title;
  final String notes;
  final String? photoUrl;
  final DateTime createdAt;

  const OrderReport({
    required this.id,
    required this.title,
    required this.notes,
    this.photoUrl,
    required this.createdAt,
  });

  factory OrderReport.fromMap(Map<String, dynamic> map) {
    return OrderReport(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      notes: (map['notes'] ?? '').toString(),
      photoUrl: map['photo_url'] as String?,
      createdAt: DateTime.tryParse((map['created_at'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}

class OrderModel {
  final String id;
  final String orderCode;
  final String animalId;
  final Map<String, dynamic> animalSnapshot;
  final String distributionType;
  final String paymentMethod;
  final int totalAmount;
  final String status;
  final DateTime createdAt;
  final List<OrderTrackingEvent> trackingEvents;
  final List<OrderReport> reports;

  const OrderModel({
    required this.id,
    required this.orderCode,
    required this.animalId,
    required this.animalSnapshot,
    required this.distributionType,
    required this.paymentMethod,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    this.trackingEvents = const [],
    this.reports = const [],
  });

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    final snapshot = map['animal_snapshot'] is Map
        ? Map<String, dynamic>.from(map['animal_snapshot'] as Map)
        : <String, dynamic>{};

    final events = (map['order_tracking_events'] as List?)
            ?.map(
              (e) => OrderTrackingEvent.fromMap(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList() ??
        const <OrderTrackingEvent>[];

    final reportList = (map['order_reports'] as List?)
            ?.map(
              (e) => OrderReport.fromMap(Map<String, dynamic>.from(e as Map)),
            )
            .toList() ??
        const <OrderReport>[];

    return OrderModel(
      id: (map['id'] ?? '').toString(),
      orderCode: (map['order_code'] ?? '').toString(),
      animalId: (map['animal_id'] ?? '').toString(),
      animalSnapshot: snapshot,
      distributionType: (map['distribution_type'] ?? 'delivery').toString(),
      paymentMethod: (map['payment_method'] ?? '').toString(),
      totalAmount: (map['total_amount'] as num?)?.toInt() ?? 0,
      status: (map['status'] ?? 'Dalam Proses').toString(),
      createdAt: DateTime.tryParse((map['created_at'] ?? '').toString()) ??
          DateTime.now(),
      trackingEvents: events,
      reports: reportList,
    );
  }

  Map<String, dynamic> toLegacyOrderMap() {
    final dateText =
        '${createdAt.day.toString().padLeft(2, '0')}/${createdAt.month.toString().padLeft(2, '0')}/${createdAt.year}';
    final animal = {
      ...animalSnapshot,
      'id': animalId,
      'price': AnimalModel.formatRupiah(totalAmount),
      'image': animalSnapshot['image_url'] ?? 'Asset/image/Sapi.png',
      'orderId': orderCode,
      'status': status,
      'order_uuid': id,
    };
    return {
      'id': id,
      'animal': animal,
      'orderId': orderCode,
      'status': status,
      'date': dateText,
    };
  }
}
