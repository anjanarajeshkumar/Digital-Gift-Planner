import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../providers/data_provider.dart';

class CsvImportScreen extends StatefulWidget {
  const CsvImportScreen({super.key});

  @override
  State<CsvImportScreen> createState() => _CsvImportScreenState();
}

class _CsvImportScreenState extends State<CsvImportScreen> {
  File? _selectedFile;
  bool _isProcessing = false;
  final _budgetController = TextEditingController(
    text: "50000",
  ); // Default budget

  Future<void> _pickFile() async {
    debugPrint("CsvImportScreen: Opening file picker...");
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result != null && result.files.single.path != null) {
        debugPrint("CsvImportScreen: File picked: ${result.files.single.path}");
        setState(() {
          _selectedFile = File(result.files.single.path!);
        });
      } else {
        debugPrint("CsvImportScreen: File picker cancelled or path null");
      }
    } catch (e) {
      debugPrint("CsvImportScreen: Error picking file: $e");
    }
  }

  Future<void> _processImport() async {
    debugPrint("CsvImportScreen: _processImport called");
    if (_selectedFile == null) {
      debugPrint("CsvImportScreen: _selectedFile is null");
      return;
    }

    final budget = double.tryParse(_budgetController.text) ?? 0.0;
    debugPrint("CsvImportScreen: Budget: $budget");

    if (budget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a valid corporate budget")),
      );
      return;
    }

    setState(() => _isProcessing = true);

    try {
      debugPrint("CsvImportScreen: Calling processCorporateCsv...");
      await Provider.of<DataProvider>(
        context,
        listen: false,
      ).processCorporateCsv(_selectedFile!, budget);
      debugPrint("CsvImportScreen: Import successful");
      if (mounted) {
        setState(() => _isProcessing = false);
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Text("Success"),
            content: const Text(
              "Employees imported and gifts auto-assigned successfully!",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text("OK"),
              ),
            ],
          ),
        );
        if (mounted) {
           Navigator.of(context).pop();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Import Employees CSV")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Upload a CSV file with columns:\nID, Name, Email, Age, DOB, Dept, Relation, Interests, Hobbies",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // File Picker Area
            InkWell(
              onTap: _pickFile,
              child: Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.grey,
                    style: BorderStyle.solid,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.grey.shade100,
                ),
                child: Column(
                  children: [
                    Icon(
                      _selectedFile != null
                          ? Icons.check_circle
                          : Icons.cloud_upload,
                      size: 48,
                      color: _selectedFile != null ? Colors.green : Colors.blue,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _selectedFile != null
                          ? "File Selected: ${_selectedFile!.path.split(Platform.pathSeparator).last}"
                          : "Tap to Select CSV File",
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),
            TextField(
              controller: _budgetController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Total Corporate Budget (₹)",
                border: OutlineInputBorder(),
                prefixText: "₹ ",
              ),
            ),

            const Spacer(),

            if (_isProcessing)
              const Center(child: CircularProgressIndicator())
            else
              ElevatedButton(
                onPressed: _selectedFile != null ? _processImport : null,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  "Start Import & Auto-Assign",
                  style: TextStyle(fontSize: 18),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
