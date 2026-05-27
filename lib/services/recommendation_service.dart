import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/gift_model.dart';
import '../core/constants/api_constants.dart';
import 'package:flutter/foundation.dart';
import 'amazon_service.dart';

class RecommendationResult {
  final List<Gift> gifts;
  final String? error;

  RecommendationResult({required this.gifts, this.error});
}

class RecommendationService {
  final String? geminiApiKey;
  final String? rapidApiKey;

  RecommendationService({this.geminiApiKey, this.rapidApiKey});
  // Mock Database of Gifts (Fallback)
  final List<Map<String, dynamic>> _giftDatabase = [
    // Wellness & Self Care
    {
      'name': 'Spa Day Voucher',
      'category': 'Wellness',
      'price': 1500.0,
      'minAge': 20,
      'maxAge': 100,
      'tags': ['calm', 'relax', 'beauty', 'self-care'],
      'suitableRelationships': ['Mom', 'Partner', 'Friend', 'Sister'],
      'priceRange': '₹1000-₹3000',
    },
    {
      'name': 'Aromatherapy Diffuser',
      'category': 'Wellness',
      'price': 900.0,
      'minAge': 18,
      'maxAge': 100,
      'tags': ['home', 'relax', 'scent', 'wellness'],
      'suitableRelationships': ['Mom', 'Friend', 'Colleague'],
      'priceRange': '₹500-₹1000',
    },
    {
      'name': 'Luxury Bath Bomb Set',
      'category': 'Wellness',
      'price': 600.0,
      'minAge': 12,
      'maxAge': 100,
      'tags': ['bath', 'relax', 'beauty'],
      'suitableRelationships': ['Friend', 'Sister', 'Mom'],
      'priceRange': '₹500-₹1000',
    },
    // Food & Gourmet
    {
      'name': 'Gourmet Chocolate Box',
      'category': 'Food',
      'price': 800.0,
      'minAge': 5,
      'maxAge': 100,
      'tags': ['food', 'sweet', 'cooking'],
      'suitableRelationships': [
        'Mom',
        'Dad',
        'Friend',
        'Partner',
        'Colleague',
        'Sibling',
      ],
      'priceRange': '₹500-₹1000',
    },
    {
      'name': 'Coffee Bean Sampler Pack',
      'category': 'Food',
      'price': 1200.0,
      'minAge': 18,
      'maxAge': 100,
      'tags': ['coffee', 'beverage', 'morning'],
      'suitableRelationships': ['Dad', 'Partner', 'Colleague', 'Friend'],
      'priceRange': '₹1000-₹3000',
    },
    {
      'name': 'Premium Tea Collection',
      'category': 'Food',
      'price': 950.0,
      'minAge': 20,
      'maxAge': 100,
      'tags': ['tea', 'beverage', 'relax', 'health'],
      'suitableRelationships': ['Mom', 'Grandparent', 'Colleague'],
      'priceRange': '₹500-₹1000',
    },
    {
      'name': 'Assorted Dry Fruits Box',
      'category': 'Food',
      'price': 600.0,
      'minAge': 10,
      'maxAge': 100,
      'tags': ['food', 'healthy', 'traditional'],
      'suitableRelationships': ['Family', 'Relative', 'Colleague'],
      'priceRange': '₹500-₹1000',
    },
    // Electronics & Tech
    {
      'name': 'Wireless Noise Cancelling Headphones',
      'category': 'Electronics',
      'price': 4500.0,
      'minAge': 12,
      'maxAge': 60,
      'tags': ['music', 'tech', 'gadget', 'travel'],
      'suitableRelationships': ['Partner', 'Sibling', 'Friend', 'Dad'],
      'priceRange': '₹3000-₹5000',
    },
    {
      'name': 'Smart Fitness Watch',
      'category': 'Electronics',
      'price': 3500.0,
      'minAge': 16,
      'maxAge': 50,
      'tags': ['fitness', 'tech', 'health', 'running'],
      'suitableRelationships': ['Partner', 'Sibling', 'Friend', 'Dad'],
      'priceRange': '₹3000-₹5000',
    },
    {
      'name': 'Portable Bluetooth Speaker',
      'category': 'Electronics',
      'price': 2200.0,
      'minAge': 14,
      'maxAge': 40,
      'tags': ['music', 'tech', 'party'],
      'suitableRelationships': ['Sibling', 'Friend', 'Partner'],
      'priceRange': '₹1000-₹3000',
    },
    {
      'name': 'Wireless Power Bank',
      'category': 'Electronics',
      'price': 1500.0,
      'minAge': 16,
      'maxAge': 60,
      'tags': ['tech', 'travel', 'utility'],
      'suitableRelationships': ['Dad', 'Partner', 'Friend'],
      'priceRange': '₹1000-₹3000',
    },
    {
      'name': 'Gaming Headset',
      'category': 'Electronics',
      'price': 2500.0,
      'minAge': 12,
      'maxAge': 35,
      'tags': ['tech', 'gaming', 'music'],
      'suitableRelationships': ['Sibling', 'Partner', 'Friend'],
      'priceRange': '₹1000-₹3000',
    },
    // Fashion & Accessories
    {
      'name': 'Personalized Leather Wallet',
      'category': 'Fashion',
      'price': 1200.0,
      'minAge': 18,
      'maxAge': 80,
      'tags': ['fashion', 'style', 'practical'],
      'suitableRelationships': ['Dad', 'Partner', 'Colleague', 'Brother'],
      'priceRange': '₹1000-₹3000',
    },
    {
      'name': 'Designer Sunglasses',
      'category': 'Fashion',
      'price': 3500.0,
      'minAge': 18,
      'maxAge': 40,
      'tags': ['fashion', 'style', 'summer'],
      'suitableRelationships': ['Partner', 'Friend', 'Sister'],
      'priceRange': '₹3000-₹5000',
    },
    {
      'name': 'Silver Pendant Necklace',
      'category': 'Fashion',
      'price': 2000.0,
      'minAge': 16,
      'maxAge': 60,
      'tags': ['jewelry', 'fashion', 'beauty'],
      'suitableRelationships': ['Partner', 'Mom', 'Friend', 'Sister'],
      'priceRange': '₹1000-₹3000',
    },
    // Books & Stationery
    {
      'name': 'Bestseller Fiction Novel',
      'category': 'Books',
      'price': 400.0,
      'minAge': 12,
      'maxAge': 90,
      'tags': ['reading', 'books', 'literature'],
      'suitableRelationships': ['Mom', 'Dad', 'Friend', 'Sibling', 'Colleague'],
      'priceRange': '₹0-₹500',
    },
    {
      'name': 'Cookbook: Master Chef',
      'category': 'Books',
      'price': 900.0,
      'minAge': 18,
      'maxAge': 80,
      'tags': ['cooking', 'food', 'books'],
      'suitableRelationships': ['Mom', 'Dad', 'Partner', 'Friend'],
      'priceRange': '₹500-₹1000',
    },
    {
      'name': 'Premium Notebook Planner',
      'category': 'Stationery',
      'price': 600.0,
      'minAge': 16,
      'maxAge': 60,
      'tags': ['writing', 'planner', 'office'],
      'suitableRelationships': ['Colleague', 'Friend', 'Student'],
      'priceRange': '₹500-₹1000',
    },
    // Decor & Home
    {
      'name': 'Desk Plant & Pot',
      'category': 'Decor',
      'price': 600.0,
      'minAge': 20,
      'maxAge': 100,
      'tags': ['nature', 'decor', 'office'],
      'suitableRelationships': ['Colleague', 'Friend', 'Mom'],
      'priceRange': '₹500-₹1000',
    },
    {
      'name': 'Photo Frame Collage',
      'category': 'Decor',
      'price': 1200.0,
      'minAge': 0,
      'maxAge': 100,
      'tags': ['memories', 'decor', 'family'],
      'suitableRelationships': ['Family', 'Mom', 'Dad', 'Partner'],
      'priceRange': '₹1000-₹3000',
    },
    // Fitness
    {
      'name': 'Yoga Mat & Blocks Set',
      'category': 'Fitness',
      'price': 1800.0,
      'minAge': 16,
      'maxAge': 60,
      'tags': ['fitness', 'health', 'yoga'],
      'suitableRelationships': ['Mom', 'Sister', 'Friend', 'Partner'],
      'priceRange': '₹1000-₹3000',
    },
    {
      'name': 'Dumbbell Set (Pair)',
      'category': 'Fitness',
      'price': 2500.0,
      'minAge': 16,
      'maxAge': 50,
      'tags': ['fitness', 'gym', 'workout'],
      'suitableRelationships': ['Brother', 'Partner', 'Friend'],
      'priceRange': '₹1000-₹3000',
    },
    // Kids & Toys
    {
      'name': 'Action Figure',
      'category': 'Toys',
      'price': 1200.0,
      'minAge': 5,
      'maxAge': 15,
      'tags': ['fun', 'toys', 'movies'],
      'suitableRelationships': ['Sibling', 'Child'],
      'priceRange': '₹1000-₹3000',
    },
    {
      'name': 'LEGO Building Set',
      'category': 'Toys',
      'price': 3500.0,
      'minAge': 6,
      'maxAge': 99,
      'tags': ['creative', 'toys', 'building'],
      'suitableRelationships': ['Child', 'Sibling', 'Friend'],
      'priceRange': '₹3000-₹5000',
    },
    {
      'name': 'Art & Craft Kit',
      'category': 'Toys',
      'price': 800.0,
      'minAge': 4,
      'maxAge': 14,
      'tags': ['creative', 'art', 'craft'],
      'suitableRelationships': ['Child', 'Sibling'],
      'priceRange': '₹500-₹1000',
    },
  ];

  Future<RecommendationResult> getRecommendations({
    required int age,
    required String relationship,
    required List<String> interests,
    required double minBudget,
    required double maxBudget,
  }) async {
    // 1. Try Gemini API First
    final gKey = geminiApiKey ?? ApiConstants.geminiApiKey;
    String? apiError;

    if (gKey.isNotEmpty) {
      try {
        final suggestions = await _getGeminiRecommendations(
          age: age,
          relationship: relationship,
          interests: interests,
          minBudget: minBudget,
          maxBudget: maxBudget,
          apiKey: gKey,
        );
        if (suggestions.isNotEmpty) {
          return RecommendationResult(gifts: suggestions);
        }
      } catch (e) {
        // Fallback to local if API fails
        debugPrint('Gemini API Error: $e');
        if (e.toString().contains('429')) {
          apiError = "AI limit reached. Using offline mode.";
        } else {
          apiError = "Could not connect to AI. Using offline mode.";
        }
      }
    } else {
      apiError = "AI key missing. Using offline mode.";
    }

    // 2. Fallback to Local Mock DB
    final localGifts = await _getLocalRecommendations(
      age: age,
      relationship: relationship,
      interests: interests,
      minBudget: minBudget,
      maxBudget: maxBudget,
    );

    // [NEW] Only return error if we have NO results at all
    // If we have local results, treat it as a success (maybe w/ warning in log)
    if (localGifts.isNotEmpty) {
      apiError = null; // Clear error to avoid scaring user
    }

    return RecommendationResult(gifts: localGifts, error: apiError);
  }

  Future<List<Gift>> _getGeminiRecommendations({
    required int age,
    required String relationship,
    required List<String> interests,
    required double minBudget,
    required double maxBudget,
    required String apiKey,
  }) async {
    final model = GenerativeModel(model: 'gemini-pro', apiKey: apiKey);

    final prompt =
        '''
      Suggest 5 unique gift ideas for a $age year old $relationship who is interested in ${interests.join(', ')}.
      The budget is between ₹$minBudget and ₹$maxBudget.
      Return ONLY a valid JSON array where each object has these fields:
      "name" (string), "category" (string), "estimated_price" (number, in Rupees), "reason" (short string explaining why it's good).
      Do not include markdown formatting like ```json or ```. Just the raw JSON array.
    ''';

    final content = [Content.text(prompt)];
    final response = await model.generateContent(content);

    if (response.text != null) {
      try {
        String cleanJson = response.text!
            .replaceAll('```json', '')
            .replaceAll('```', '')
            .trim();
        List<dynamic> data = jsonDecode(cleanJson);
        final amazonService = AmazonService(apiKey: rapidApiKey);

        List<Gift> gifts = [];
        for (var item in data) {
          String name = item['name'];
          double price = (item['estimated_price'] as num).toDouble();
          String imageUrl = '';
          String? amazonUrl = _generateAmazonUrl(name);

          // Fetch Real Amazon Data
          final amazonData = await amazonService.searchProduct(name);
          if (amazonData != null) {
            if (amazonData['image'] != null) imageUrl = amazonData['image'];
            if (amazonData['price'] != null) {
              // Price format might be "$ 29.99" or "₹ 2,999", simple parsing
              String pStr = amazonData['price'].toString().replaceAll(
                RegExp(r'[^0-9.]'),
                '',
              );
              double? realPrice = double.tryParse(pStr);
              if (realPrice != null) price = realPrice;
            }
            if (amazonData['url'] != null) amazonUrl = amazonData['url'];
          }

          gifts.add(
            Gift(
              id: DateTime.now().microsecondsSinceEpoch.toString() + name,
              name: name,
              price: price,
              category: item['category'],
              priceRange: '₹$price',
              reason: item['reason'],
              imageUrl: imageUrl,
              amazonUrl: amazonUrl,
            ),
          );
        }
        return gifts;
      } catch (e) {
        debugPrint('Error parsing Gemini response or fetching Amazon data: $e');
        return [];
      }
    }
    return [];
  }

  Future<List<Gift>> _getLocalRecommendations({
    required int age,
    required String relationship,
    required List<String> interests,
    required double minBudget,
    required double maxBudget,
  }) async {
    // Simulate delay
    // await Future.delayed(const Duration(milliseconds: 800)); // Make sync for cleaner fallback

    Set<Gift> uniqueRecommendations = {};

    // 1. Strict Filtering
    var strictMatches = _filterGifts(
      age: age,
      relationship: relationship,
      interests: interests,
      minBudget: minBudget,
      maxBudget: maxBudget,
      strictMode: true,
    );
    uniqueRecommendations.addAll(strictMatches);

    // 2. Fuzzy Matching
    if (uniqueRecommendations.length < 3) {
      var relaxedMatches = _filterGifts(
        age: age,
        relationship: relationship,
        interests: interests,
        minBudget: minBudget * 0.8,
        maxBudget: maxBudget * 1.2,
        strictMode: false,
      );
      uniqueRecommendations.addAll(relaxedMatches);
    }

    // 3. Fallback: Generic High-Rated Items
    if (uniqueRecommendations.length < 3) {
      var generics = _giftDatabase
          .where((item) {
            int itemMin = item['minAge'];
            int itemMax = item['maxAge'];
            double price = (item['price'] as num).toDouble();
            return (age >= itemMin && age <= itemMax) &&
                (price >= minBudget && price <= maxBudget);
          })
          .take(3)
          .map(
            (item) => _mapToGift(item, "Popular choice for this age & budget"),
          )
          .toList();
      uniqueRecommendations.addAll(generics);
    }

    // 4. Ultimate Fallback
    if (uniqueRecommendations.isEmpty) {
      var cheapAndBest = _giftDatabase
          .where((item) {
            return (item['price'] as num).toDouble() <= maxBudget;
          })
          .take(3)
          .map((e) => _mapToGift(e, "Budget-friendly suggestion"))
          .toList();
      uniqueRecommendations.addAll(cheapAndBest);
    }

    List<Gift> finalGifts = uniqueRecommendations.take(5).toList();

    // Enrich with Amazon Data
    final amazonService = AmazonService(apiKey: rapidApiKey);
    List<Gift> enrichedGifts = [];

    for (var gift in finalGifts) {
      try {
        final amazonData = await amazonService.searchProduct(gift.name);
        if (amazonData != null) {
          String imageUrl = gift.imageUrl;
          double price = gift.price;
          String amazonUrl = gift.amazonUrl ?? "";

          if (amazonData['image'] != null) imageUrl = amazonData['image'];
          if (amazonData['price'] != null) {
            String pStr = amazonData['price'].toString().replaceAll(
              RegExp(r'[^0-9.]'),
              '',
            );
            double? realPrice = double.tryParse(pStr);
            if (realPrice != null) price = realPrice;
          }
          if (amazonData['url'] != null) amazonUrl = amazonData['url'];

          enrichedGifts.add(
            gift.copyWith(
              imageUrl: imageUrl,
              price: price,
              amazonUrl: amazonUrl,
              priceRange: '₹$price',
            ),
          );
        } else {
          enrichedGifts.add(gift);
        }
      } catch (e) {
        debugPrint('Error enriching gift ${gift.name}: $e');
        enrichedGifts.add(gift);
      }
    }

    return enrichedGifts;
  }

  List<Gift> _filterGifts({
    required int age,
    required String relationship,
    required List<String> interests,
    required double minBudget,
    required double maxBudget,
    required bool strictMode,
  }) {
    List<Gift> results = [];

    for (var item in _giftDatabase) {
      double price = (item['price'] as num).toDouble();

      if (price < minBudget || price > maxBudget) continue;

      int itemMinAge = item['minAge'];
      int itemMaxAge = item['maxAge'];
      if (strictMode) {
        if (age < itemMinAge || age > itemMaxAge) continue;
      } else {
        if (age < (itemMinAge - 5) || age > (itemMaxAge + 5)) continue;
      }

      List<String> validRels = (item['suitableRelationships'] as List)
          .cast<String>();
      bool relMatch =
          validRels.contains(relationship) ||
          validRels.contains('Family') &&
              ['Mom', 'Dad', 'Sibling'].contains(relationship);

      if (strictMode && !relMatch) continue;

      List<String> tags = (item['tags'] as List).cast<String>();
      int matchScore = 0;
      String matchedInterest = "";

      if (interests.isEmpty) {
        matchScore = 1;
      } else {
        for (var i in interests) {
          if (tags.contains(i.toLowerCase())) {
            matchScore += 2;
            matchedInterest = i;
          } else {
            for (var tag in tags) {
              if (tag.contains(i.toLowerCase())) {
                matchScore += 1;
              }
            }
          }
        }
      }

      if (strictMode) {
        if (interests.isNotEmpty && matchScore == 0) continue;
      }

      if (matchScore > 0 || !strictMode) {
        String reason = "";
        if (matchedInterest.isNotEmpty) {
          reason =
              "Great for $relationship who fits the '$matchedInterest' data.";
        } else if (relMatch) {
          reason = "Perfect for a $relationship.";
        } else {
          reason = "A popular choice within your budget.";
        }

        results.add(_mapToGift(item, reason));
      }
    }
    return results;
  }

  Gift _mapToGift(Map<String, dynamic> item, String reason) {
    return Gift(
      id: DateTime.now().microsecondsSinceEpoch.toString() + item['name'],
      name: item['name'],
      price: (item['price'] as num).toDouble(),
      category: item['category'],
      priceRange: item['priceRange'],
      reason: reason,
      amazonUrl: _generateAmazonUrl(item['name']),
    );
  }

  String _generateAmazonUrl(String query) {
    String encodedQuery = Uri.encodeComponent(query);
    return "https://www.amazon.in/s?k=$encodedQuery&tag=giftplanner-21";
  }
}
