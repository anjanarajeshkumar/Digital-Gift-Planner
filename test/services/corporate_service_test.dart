import 'package:flutter_test/flutter_test.dart';
import 'package:digital_gift_planner/services/corporate_service.dart';
import 'package:digital_gift_planner/models/gift_model.dart';

void main() {
  group('CorporateService Tests', () {
    final service = CorporateService();

    final List<Gift> mockGifts = [
      Gift(
        id: '1',
        name: 'Tech Gadget',
        category: 'Electronics',
        price: 100.0,
        imageUrl: '',
        amazonUrl: '',
      ),
      Gift(
        id: '2',
        name: 'Book',
        category: 'Reading',
        price: 20.0,
        imageUrl: '',
        amazonUrl: '',
      ),
      Gift(
        id: '3',
        name: 'Expensive Watch',
        category: 'Accessories',
        price: 5000.0,
        imageUrl: '',
        amazonUrl: '',
      ),
    ];

    test('autoAssignGifts allocates budget correctly', () {
      final employees = [
        {
          'id': '1',
          'name': 'Alice',
          'interests': ['Electronics'],
        },
        {
          'id': '2',
          'name': 'Bob',
          'interests': ['Reading'],
        },
      ];

      final totalBudget = 400.0;
      // Per employee budget = 200.0

      final assignments = service.autoAssignGifts(
        totalBudget,
        employees,
        mockGifts,
      );

      expect(assignments.length, 2);
      expect(assignments[0]['allocatedBudget'], 200.0);
    });

    test('autoAssignGifts suggests suitable gifts within budget', () {
      final employees = [
        {
          'id': '1',
          'name': 'Alice',
          'interests': ['Electronics'],
        },
      ];

      final totalBudget = 250.0; // 250 per employee

      final assignments = service.autoAssignGifts(
        totalBudget,
        employees,
        mockGifts,
      );
      final assignedGifts = assignments[0]['assignedGifts'] as List<Gift>;

      expect(assignedGifts.isNotEmpty, true);
      expect(assignedGifts.first.name, 'Tech Gadget');
      expect(assignedGifts.first.price, lessThanOrEqualTo(250.0));
    });

    test('autoAssignGifts does not suggest over-budget gifts', () {
      final employees = [
        {
          'id': '3',
          'name': 'Charlie',
          'interests': ['Accessories'],
        },
      ];

      final totalBudget = 200.0; // 200 per employee, Watch is 5000

      final assignments = service.autoAssignGifts(
        totalBudget,
        employees,
        mockGifts,
      );
      final assignedGifts = assignments[0]['assignedGifts'] as List<Gift>;

      expect(assignedGifts.isEmpty, true);
    });
  });
}
