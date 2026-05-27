import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/data_provider.dart';
import '../../core/utils/ui_utils.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _budgetController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter email';
                  }
                  final emailRegex = RegExp(
                    r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                  );
                  if (!emailRegex.hasMatch(value)) {
                    return 'Invalid email format';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'Username'),
                validator: (value) => value!.length >= 3 ? null : 'Min 3 chars',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (value) => value!.length >= 6 ? null : 'Min 6 chars',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _budgetController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Total Monthly/Event Budget',
                  hintText: 'e.g. 5000',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Enter budget';
                  if (double.tryParse(value) == null) return 'Invalid number';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Consumer<AuthProvider>(
                builder: (context, auth, _) {
                  return auth.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              if (_formKey.currentState!.validate()) {
                                final error = await auth.register(
                                  _emailController.text,
                                  _usernameController.text,
                                  _passwordController.text,
                                );
                                if (error == null && context.mounted) {
                                  // Save Budget
                                  final budget =
                                      double.tryParse(_budgetController.text) ??
                                      0.0;
                                  await context
                                      .read<DataProvider>()
                                      .setTotalBudget(budget);

                                  if (context.mounted) {
                                    UIUtils.showSnackBar(
                                      context,
                                      'Registration Successful! Please login.',
                                    );
                                    Navigator.pop(context);
                                  }
                                } else if (context.mounted) {
                                  UIUtils.showSnackBar(
                                    context,
                                    error ?? 'Registration Failed.',
                                    isError: true,
                                  );
                                }
                              }
                            },
                            child: const Text('Register'),
                          ),
                        );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
