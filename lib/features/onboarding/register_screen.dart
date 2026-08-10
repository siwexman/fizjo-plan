import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/mock_data.dart';
import '../../models/patient.dart';
import '../../providers/providers.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  final String? qrToken;
  const RegisterScreen({super.key, this.qrToken});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final patient = Patient(
      id: 'pat-1',
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      physioIds: [MockData.physio.id],
      activePhysioId: MockData.physio.id,
    );
    ref.read(sessionProvider.notifier).login(patient);
    context.go('/app/plan');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rejestracja')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.verified, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Kod QR zweryfikowany.\nZostales przypisany do: ${MockData.physio.fullName}',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _field(
                  _firstName,
                  'Imie',
                  (v) => (v == null || v.isEmpty) ? 'Podaj imie' : null,
                ),
                const SizedBox(height: 16),
                _field(
                  _lastName,
                  'Nazwisko',
                  (v) => (v == null || v.isEmpty) ? 'Podaj nazwisko' : null,
                ),
                const SizedBox(height: 16),
                _field(_email, 'E-mail', (v) {
                  if (v == null || v.isEmpty) return 'Podaj e-mail';
                  if (!v.contains('@')) return 'Nieprawidlowy e-mail';
                  return null;
                }, keyboard: TextInputType.emailAddress),
                const SizedBox(height: 16),
                _field(
                  _phone,
                  'Telefon (opcjonalnie)',
                  null,
                  keyboard: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'Haslo',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) =>
                      (v == null || v.length < 6) ? 'Min. 6 znakow' : null,
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Zarejestruj sie'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String? Function(String?)? validator, {
    TextInputType? keyboard,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      validator: validator,
      keyboardType: keyboard,
    );
  }
}
