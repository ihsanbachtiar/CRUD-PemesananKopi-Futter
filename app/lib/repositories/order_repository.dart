import '../models/order_model.dart';
import '../services/api_service.dart';

class OrderRepository {
  final ApiService _apiService;

  OrderRepository(this._apiService);

  Future<List<Order>> fetchOrders() async {
    final response = await _apiService.getRequest('/orders');
    if (response is List) {
      return response.map((e) => Order.fromJson(e)).toList();
    }
    return [];
  }

  Future<Order> getOrder(int id) async {
    final response = await _apiService.getRequest('/orders/\$id');
    return Order.fromJson(response);
  }

  Future<Order> createOrder(Order order) async {
    final response = await _apiService.postRequest('/orders', order.toJson());
    return Order.fromJson(response);
  }

  Future<void> updateOrder(Order order) async {
    await _apiService.putRequest('/orders/\${order.id}', order.toJson());
  }

  Future<void> deleteOrder(int id) async {
    await _apiService.deleteRequest('/orders/\$id');
  }
}
