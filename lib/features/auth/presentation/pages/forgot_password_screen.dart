import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final _emailController = TextEditingController();

  void _submit() {
    if (_emailController.text.isNotEmpty) {
      context.read<AuthCubit>().resetUserPassword(_emailController.text.trim());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an email address')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.black87),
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
          } else if (state is AuthInitial) {
             ScaffoldMessenger.of(context).showSnackBar(
               const SnackBar(
                 content: Text('Reset link sent successfully!'),
                 behavior: SnackBarBehavior.floating,
               )
             );
             Navigator.pop(context);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                 Icon(Icons.lock_reset_rounded, size: 100, color: theme.colorScheme.primary),
                 const SizedBox(height: 32),
                 Text(
                   'Forgot Password?',
                   style: theme.textTheme.displayLarge?.copyWith(fontSize: 28),
                   textAlign: TextAlign.center,
                 ),
                 const SizedBox(height: 16),
                 Text(
                   'No worries! Enter your email address below and we will send you a link to reset your password.',
                   style: theme.textTheme.bodyMedium?.copyWith(height: 1.5, fontSize: 16),
                   textAlign: TextAlign.center,
                 ),
                 const SizedBox(height: 48),
                 TextFormField(
                   controller: _emailController,
                   decoration: InputDecoration(
                     labelText: 'Email Address', 
                     prefixIcon: Icon(Icons.email_outlined, color: theme.colorScheme.primary),
                   ),
                 ),
                 const SizedBox(height: 32),
                 if (state is AuthLoading)
                   const Center(child: CircularProgressIndicator())
                 else
                   ElevatedButton(
                     onPressed: _submit,
                     child: const Text('SEND RESET LINK'),
                   ),
              ],
            ),
          );
        }
      ),
    );
  }
}
