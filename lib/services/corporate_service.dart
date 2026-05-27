import 'dart:io';

import 'package:csv/csv.dart' as csv;
import 'package:flutter/foundation.dart';

import '../models/gift_model.dart';

class CorporateService {
  // Parse Employee CSV
  Future<List<Map<String, dynamic>>> parseEmployeeCsv(File file) async {
    debugPrint("CorporateService: Parsing CSV file at ${file.path}");
    try {
      String fileContent = await file.readAsString();
      // Normalize line endings
      fileContent = fileContent.replaceAll('\r\n', '\n').replaceAll('\r', '\n');

      debugPrint(
        "CorporateService: Read content (${fileContent.length} chars). Preview: ${fileContent.substring(0, fileContent.length > 100 ? 100 : fileContent.length).replaceAll('\n', '\\n')}",
      );

      final fields = const csv.CsvDecoder().convert(fileContent);

      debugPrint(
        "CorporateService: Parsed ${fields.length} rows (including header)",
      );

      // Remove header row
      if (fields.isNotEmpty) {
        debugPrint("CorporateService: Header row: ${fields[0]}");
        fields.removeAt(0);
      }

      List<Map<String, dynamic>> employees = [];
      for (var row in fields) {
        debugPrint(
          "CorporateService: Processing row (len=${row.length}): $row",
        );
        // Expected CSV: id, name, email, age, dob, department, relationship, interests, hobbies
        if (row.length < 9) {
          debugPrint(
            "CorporateService: Skipping invalid row. Expected 9 columns, got ${row.length}",
          );
          continue;
        }

        employees.add({
          'id': row[0].toString(),
          'name': row[1].toString(),
          'email': row[2].toString(),
          'age': int.tryParse(row[3].toString()) ?? 0,
          'dob': row[4].toString(), // YYYY-MM-DD
          'department': row[5].toString(),
          'relationship': row[6].toString(),
          'interests': row[7].toString().split(','), // Comma separated
          'hobbies': row[8].toString().split(','),
        });
      }
      debugPrint(
        "CorporateService: Successfully parsed ${employees.length} employees",
      );
      return employees;
    } catch (e) {
      debugPrint("CorporateService: Error parsing CSV: $e");
      rethrow;
    }
  }

  // Auto Assign Gifts
  List<Map<String, dynamic>> autoAssignGifts(
    double totalBudget,
    List<Map<String, dynamic>> employees,
    List<Gift> availableGifts,
  ) {
    if (employees.isEmpty) return [];

    final double perEmployeeBudget = totalBudget / employees.length;
    List<Map<String, dynamic>> assignments = [];

    for (var employee in employees) {
      final List<String> interests = List<String>.from(employee['interests']);

      // Filter gifts by interest and budget
      // This is a naive implementation; a real one would be more sophisticated
      var suitableGifts = availableGifts.where((gift) {
        bool matchesInterest = interests.any(
          (i) =>
              gift.category.toLowerCase().contains(i.toLowerCase().trim()) ||
              gift.name.toLowerCase().contains(i.toLowerCase().trim()),
        );
        return matchesInterest && gift.price <= perEmployeeBudget;
      }).toList();

      // [NEW] Fallback if no specific interest match found
      if (suitableGifts.isEmpty) {
        // Try to find generic gifts within budget
        suitableGifts = availableGifts
            .where(
              (g) =>
                  g.price <= perEmployeeBudget &&
                  (g.category == 'General' || g.category == 'Office'),
            )
            .toList();
      }

      // [NEW] Ultimate fallback: just pick anything within budget
      if (suitableGifts.isEmpty) {
        suitableGifts = availableGifts
            .where((g) => g.price <= perEmployeeBudget)
            .toList();
      }

      // Sort by price descending (use max budget)
      suitableGifts.sort((a, b) => b.price.compareTo(a.price));

      List<Gift> assigned = suitableGifts.take(3).toList(); // Top 3 suggestions

      assignments.add({
        'employee': employee,
        'assignedGifts': assigned,
        'allocatedBudget': perEmployeeBudget,
      });
    }

    return assignments;
  }
}
