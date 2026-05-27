import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';

class AmazonService {
  final String? apiKey;
  AmazonService({this.apiKey});

  Future<Map<String, dynamic>?> searchProduct(String query) async {
    // If no key is provided, skip API call to save rate limit/errors
    final key = apiKey ?? ApiConstants.rapidApiKey;

    if (key.isEmpty) {
      return null;
    }

    final url = Uri.parse(
      'https://${ApiConstants.rapidApiHost}/search?query=${Uri.encodeComponent(query)}&page=1&country=IN',
    );

    try {
      final response = await http.get(
        url,
        headers: {
          'x-rapidapi-key': key,
          'x-rapidapi-host': ApiConstants.rapidApiHost,
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['data'] != null &&
            data['data']['products'] != null &&
            (data['data']['products'] as List).isNotEmpty) {
          final product = data['data']['products'][0];
          return {
            'image': product['product_photo'],
            'price': product['product_price'],
            'rating': product['product_star_rating'],
            'url': product['product_url'],
          };
        }
      } else {
        debugPrint(
          'Amazon API Error: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Amazon API Exception: $e');
    }
    return null;
  }
}
