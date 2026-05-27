import '../models/gift_model.dart';

class ApiService {
  Future<List<Gift>> fetchTrendingGifts() async {
    // Mock API Call
    await Future.delayed(const Duration(seconds: 1));

    return [
      Gift(
        id: '101',
        name: 'Kindle Paperwhite',
        price: 139.99,
        category: 'Electronics',
      ),
      Gift(
        id: '102',
        name: 'Echo Dot (5th Gen)',
        price: 49.99,
        category: 'Electronics',
      ),
      Gift(
        id: '103',
        name: 'Instant Pot Duo',
        price: 89.99,
        category: 'Kitchen',
      ),
      Gift(
        id: '104',
        name: 'Fujifilm Instax Mini',
        price: 76.00,
        category: 'Camera',
      ),
    ];
  }
}
