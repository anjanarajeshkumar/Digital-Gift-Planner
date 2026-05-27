import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../providers/data_provider.dart';
import '../../models/contact_model.dart';
import 'package:intl/intl.dart';
import '../../core/utils/ui_utils.dart';

class AddContactScreen extends StatefulWidget {
  const AddContactScreen({super.key});

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _relationController = TextEditingController();
  final _interestsController = TextEditingController();
  String _eventType = 'Birthday';
  DateTime? _dob;
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Contact')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) => (v != null && v.trim().length > 1)
                    ? null
                    : 'Name too short',
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(1900),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    setState(() => _dob = date);
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'Date of Birth'),
                  child: Text(
                    _dob == null
                        ? 'Select Date'
                        : DateFormat('yyyy-MM-dd').format(_dob!),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _relationController,
                decoration: const InputDecoration(
                  labelText: 'Relationship (e.g. Mom, Friend)',
                ),
                validator: (v) =>
                    (v != null && v.trim().isNotEmpty) ? null : 'Required',
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _eventType,
                decoration: const InputDecoration(
                  labelText: 'Primary Event Type',
                ),
                items: ['Birthday', 'Anniversary', 'Custom']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _eventType = v!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _interestsController,
                decoration: const InputDecoration(
                  labelText: 'Interests (comma separated)',
                  helperText: 'Used for AI recommendations',
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving
                      ? null
                      : () async {
                          if (_formKey.currentState!.validate() &&
                              _dob != null) {
                            setState(() => _isSaving = true);
                            final newContact = Contact(
                              id: const Uuid().v4(),
                              name: _nameController.text,
                              dob: _dob!,
                              relationship: _relationController.text,
                              eventType: _eventType,
                              interests: _interestsController.text
                                  .split(',')
                                  .map((e) => e.trim())
                                  .toList(),
                            );
                            debugPrint(
                              'Attempting to add contact: ${newContact.name}',
                            );

                            try {
                              debugPrint('Calling DataProvider.addContact');
                              await context.read<DataProvider>().addContact(
                                newContact,
                              );
                              debugPrint('DataProvider.addContact completed');
                              if (context.mounted) {
                                UIUtils.showSnackBar(
                                  context,
                                  'Contact Added Successfully',
                                );
                                // Reset form
                                _nameController.clear();
                                _relationController.clear();
                                _interestsController.clear();
                                setState(() {
                                  _dob = null;
                                  _isSaving = false;
                                });
                                Navigator.pop(
                                  context,
                                ); // Go back to list to see it
                              }
                            } catch (e) {
                              debugPrint('Error adding contact: $e');
                              if (context.mounted) {
                                setState(() => _isSaving = false);
                                UIUtils.showSnackBar(
                                  context,
                                  'Failed to add contact: $e',
                                  isError: true,
                                );
                              }
                            }
                          } else if (_dob == null) {
                            UIUtils.showSnackBar(
                              context,
                              'Please select Date of Birth',
                              isError: true,
                            );
                          }
                        },
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save Contact'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
