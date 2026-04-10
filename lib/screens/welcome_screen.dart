import 'package:flutter/material.dart';
import 'package:dorsipad/l10n/app_localizations.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _userNameController = TextEditingController();
  // final _sessionNameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _userNameController.dispose();
    // _sessionNameController.dispose();
    super.dispose();
  }

  void _handleStartSession() {
    if (_formKey.currentState!.validate()) {
      // Pasar datos a HomeScreen
      Navigator.of(context).pushReplacementNamed(
        '/home',
        arguments: {
          'userName': _userNameController.text,
          'sessionName': 'Trial 1', // Sesión por defecto
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.appTitle),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Encabezado
                Text(
                  AppLocalizations.of(context)!.welcome,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2D6A4F),
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context)!.enterYourData,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: const Color(0xFF666666),
                      ),
                ),
                const SizedBox(height: 40),

                // Campo: Nombre del usuario
                Text(
                  AppLocalizations.of(context)!.userName,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF333333),
                      ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _userNameController,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.userNameHint,
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return AppLocalizations.of(context)!.userNameError;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Campo: Nombre de sesión (comentado - usar sesión por defecto)
                // Text(
                //   'Nombre de la sesión',
                //   style: Theme.of(context).textTheme.labelLarge?.copyWith(
                //         fontWeight: FontWeight.w600,
                //         color: const Color(0xFF333333),
                //       ),
                // ),
                // const SizedBox(height: 8),
                // TextFormField(
                //   controller: _sessionNameController,
                //   decoration: InputDecoration(
                //     hintText: 'Ej: Sesión 1 - Pie Derecho',
                //     prefixIcon: const Icon(Icons.edit_note_outlined),
                //     border: OutlineInputBorder(
                //       borderRadius: BorderRadius.circular(8),
                //     ),
                //   ),
                //   validator: (value) {
                //     if (value == null || value.isEmpty) {
                //       return 'Por favor ingresa el nombre de la sesión';
                //     }
                //     return null;
                //   },
                // ),
                const SizedBox(height: 48),

                // Botón: Iniciar Sesión
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    onPressed: _handleStartSession,
                    child: Text(
                      AppLocalizations.of(context)!.startSession,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
