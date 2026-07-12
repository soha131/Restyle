import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../../../../core/routes/app_routes.dart';

class SetupProfileView extends StatefulWidget {
  const SetupProfileView({super.key});

  @override
  State<SetupProfileView> createState() => _SetupProfileViewState();
}

class _SetupProfileViewState extends State<SetupProfileView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final state = context.read<AuthCubit>().state;
      if (state is Authenticated) {
        context.read<AuthCubit>().setupProfile(
          state.user,
          _nameController.text.trim(),
          _phoneController.text.trim(),
          _cityController.text.trim(),
          null, // Implement image picker independently later
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
        automaticallyImplyLeading: false, 
        elevation: 1,
      ),
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
             ScaffoldMessenger.of(context).showSnackBar(
               SnackBar(
                 content: Text(state.message),
                 backgroundColor: theme.colorScheme.error,
                 behavior: SnackBarBehavior.floating,
               )
             );
          } else if (state is Authenticated) {
             Navigator.pushReplacementNamed(context, AppRoutes.home);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                   Center(
                     child: Stack(
                       children: [
                         Container(
                           width: 120,
                           height: 120,
                           decoration: BoxDecoration(
                             color: theme.colorScheme.primary.withOpacity(0.1),
                             shape: BoxShape.circle,
                             border: Border.all(color: theme.colorScheme.primary, width: 2),
                           ),
                           child: Icon(Icons.person, size: 60, color: theme.colorScheme.primary),
                         ),
                         Positioned(
                           bottom: 0,
                           right: 0,
                           child: Container(
                             padding: const EdgeInsets.all(4),
                             decoration: BoxDecoration(
                               color: theme.colorScheme.primary,
                               shape: BoxShape.circle,
                             ),
                             child: const Icon(Icons.camera_alt, color: Colors.white, size: 24),
                           ),
                         )
                       ],
                     ),
                   ),
                   const SizedBox(height: 16),
                   Text(
                     'Upload Avatar',
                     textAlign: TextAlign.center,
                     style: theme.textTheme.bodyMedium?.copyWith(
                       color: theme.colorScheme.primary,
                       fontWeight: FontWeight.bold,
                     ),
                   ),
                   const SizedBox(height: 32),
                   TextFormField(
                     controller: _nameController,
                     decoration: InputDecoration(
                       labelText: 'Full Name',
                       prefixIcon: Icon(Icons.badge_outlined, color: theme.colorScheme.primary),
                     ),
                     validator: (v) => v!.isEmpty ? 'We need to know what to call you!' : null,
                   ),
                   const SizedBox(height: 20),
                   TextFormField(
                     controller: _phoneController,
                     keyboardType: TextInputType.phone,
                     decoration: InputDecoration(
                       labelText: 'Phone Number',
                       prefixIcon: Icon(Icons.phone_outlined, color: theme.colorScheme.primary),
                     ),
                   ),
                   const SizedBox(height: 20),
                   TextFormField(
                     controller: _cityController,
                     decoration: InputDecoration(
                       labelText: 'City',
                       prefixIcon: Icon(Icons.location_city_outlined, color: theme.colorScheme.primary),
                     ),
                     validator: (v) => v!.isEmpty ? 'Required for local trading' : null,
                   ),
                   const SizedBox(height: 48),
                   if (state is AuthLoading)
                     const Center(child: CircularProgressIndicator())
                   else
                     ElevatedButton(
                       onPressed: _submit,
                       child: const Text('SAVE & CONTINUE'),
                     ),
                ],
              ),
            ),
          );
        }
      ),
    );
  }
}
