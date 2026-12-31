import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:medicare/core/utils/validators.dart';
import 'package:medicare/core/widgets/common_widgets.dart';
import 'package:medicare/features/auth/presentation/providers/auth_provider.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});
  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    _name = TextEditingController(text: auth.name);
    _email = TextEditingController(text: auth.email);
    _phone = TextEditingController(text: auth.phone);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      showFeedback(context, 'Please fix the errors in the form', error: true);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    context.read<AuthProvider>().updateProfile(
      name: _name.text,
      email: _email.text,
      phone: _phone.text,
    );
    Navigator.pop(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Profile updated'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) => ScreenShell(
    title: 'Edit Profile',
    child: Form(
      key: _formKey,
      child: PageBody(
        children: [
          const Text(
            'Personal information',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _name,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            validator: Validators.name,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: Validators.email,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              prefixIcon: Icon(Icons.mail),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            validator: Validators.optionalPhone,
            decoration: const InputDecoration(
              labelText: 'Phone (optional)',
              prefixIcon: Icon(Icons.phone),
              hintText: '03001234567',
            ),
          ),
          const SizedBox(height: 22),
          primaryButton('Save Changes', _save),
        ],
      ),
    ),
  );
}
