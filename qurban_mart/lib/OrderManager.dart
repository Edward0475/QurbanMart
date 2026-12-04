import 'services/order_service.dart';

class OrderManager {
  static final OrderService _orderService = OrderService();
  static List<Map<String, dynamic>> myOrders = [];

  static Future<void> loadOrders() async {
    try {
      final orders = await _orderService.getMyOrders();
      myOrders = orders.map((o) => o.toLegacyOrderMap()).toList();
    } catch (_) {}
  }

  static void addOrder(Map<String, dynamic> animal) {
    String orderId =
        (animal['orderId'] ??
                '#QM${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}')
            .toString();
    Map<String, dynamic> newOrder = {
      'animal': animal,
      'orderId': orderId,
      'status': (animal['status'] ?? 'Dalam Proses').toString(),
      'date': 'Hari ini',
    };
    myOrders.insert(0, newOrder);
  }
}
