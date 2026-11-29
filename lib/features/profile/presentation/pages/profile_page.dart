import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_message.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../auth/domain/auth_repository.dart';
import '../../../auth/domain/auth_validators.dart';
import '../../../auth/domain/customer_profile.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late Future<CustomerProfile> _profile;
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _city = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  var _saving = false;
  CustomerProfile? _loadedProfile;

  @override
  void initState() {
    super.initState();
    _profile = _load();
  }

  @override
  void dispose() {
    for (final controller in [_firstName, _lastName, _city, _address, _phone]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<CustomerProfile> _load() async {
    final profile = await context.read<AuthRepository>().getProfile();
    _loadedProfile = profile;
    _firstName.text = profile.firstName;
    _lastName.text = profile.lastName;
    _city.text = profile.city;
    _address.text = profile.address ?? '';
    _phone.text = profile.phone ?? '';
    return profile;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _loadedProfile == null) return;
    setState(() => _saving = true);
    try {
      await context.read<AuthRepository>().updateProfile(
            CustomerProfile(
              firstName: _firstName.text.trim(),
              lastName: _lastName.text.trim(),
              city: _city.text.trim(),
              email: _loadedProfile!.email,
              address:
                  _address.text.trim().isEmpty ? null : _address.text.trim(),
              phone: _phone.text.trim().isEmpty ? null : _phone.text.trim(),
            ),
          );
      if (mounted) {
        setState(() => _profile = _load());
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Perfil actualizado en esta sesión demo.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage(error))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mi perfil')),
        body: FutureBuilder<CustomerProfile>(
          future: _profile,
          builder: (_, snapshot) {
            if (snapshot.hasError) {
              return ErrorState(
                message: errorMessage(snapshot.error),
                onRetry: () => setState(() => _profile = _load()),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  TextFormField(
                    controller: _firstName,
                    decoration: const InputDecoration(labelText: 'Nombre'),
                    validator: AuthValidators.requiredName,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _lastName,
                    decoration: const InputDecoration(labelText: 'Apellidos'),
                    validator: AuthValidators.requiredName,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _city,
                    decoration: const InputDecoration(labelText: 'Ciudad'),
                    validator: AuthValidators.requiredName,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _address,
                    decoration: const InputDecoration(
                        labelText: 'Dirección (opcional)'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration:
                        const InputDecoration(labelText: 'Teléfono (opcional)'),
                    validator: (value) {
                      final phone = (value ?? '').trim();
                      final hasNineDigits = phone.length == 9 &&
                          phone.codeUnits.every(
                              (codeUnit) => codeUnit >= 48 && codeUnit <= 57);
                      return phone.isNotEmpty && !hasNineDigits
                          ? 'Introduce 9 dígitos o deja el campo vacío.'
                          : null;
                    },
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Email'),
                    subtitle: Text(snapshot.data!.email),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_saving ? 'Guardando…' : 'Guardar cambios'),
                  ),
                ],
              ),
            );
          },
        ),
      );
}
