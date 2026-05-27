import 'package:flutter_test/flutter_test.dart';
import 'package:digital_gift_planner/services/recommendation_service.dart';

void main() {
  group('RecommendationService Tests', () {
    late RecommendationService service;

    setUp(() {
      service = RecommendationService();
    });

    test(
      'Should return gifts from local fallback when API key is missing/invalid',
      () async {
        final result = await service.getRecommendations(
          age: 25,
          relationship: 'Friend',
          interests: ['music'],
          minBudget: 500,
          maxBudget: 2000,
        );

        expect(result.gifts.length, greaterThan(0));
        expect(result.gifts.first.name.isNotEmpty, true);
      },
    );

    test('Filtering logic works', () async {
      // Use budgets that should filter some items
      final result = await service.getRecommendations(
        age: 25,
        relationship: 'Mom',
        interests: ['wellness'],
        minBudget: 1000,
        maxBudget: 3000,
      );

      for (var gift in result.gifts) {
        expect(gift.price >= 1000 && gift.price <= 3000, true);
      }
    });

    test('Should fallback to generic items if no strict match found', () async {
      // Unlikely combo to force fallback
      final gifts = await service.getRecommendations(
        age: 99,
        relationship: 'Colleague',
        interests: ['Rocket Science'],
        minBudget: 100,
        maxBudget: 500,
      );

      expect(gifts, isNotEmpty);
      // Should find at least "Bestseller Fiction Novel" or generic popular choices
    });
  });
}
