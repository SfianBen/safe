import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';

class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _pinController = TextEditingController();
  final _panicPinController = TextEditingController();
  final _masterController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Initialisation SafeVault")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.shield_outlined, size: 80, color: Colors.teal),
              const SizedBox(height: 20),
              const Text("Configurez votre sécurité maximale.", textAlign: TextAlign.center),
              const SizedBox(height: 30),
              CustomTextField(
                label: "Code PIN (Accès normal)",
                controller: _pinController,
                keyboardType: TextInputType.number,
                obscureText: true,
              ),
              CustomTextField(
                label: "Panic PIN (Double coffre)",
                controller: _panicPinController,
                keyboardType: TextInputType.number,
                obscureText: true,
              ),
              const SizedBox(height: 10),
              const Text("⚠️ Le Panic PIN ouvre un coffre séparé. Ne l'oubliez pas.",
                  style: TextStyle(fontSize: 12, color: Colors.orange)),
              const SizedBox(height: 20),
              CustomTextField(
                label: "Mot de passe Maître (Secours)",
                controller: _masterController,
                obscureText: true,
              ),
              const SizedBox(height: 40),
              FilledButton(
                onPressed: () async {
                  if (_pinController.text.length < 4 || _panicPinController.text.length < 4) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("PIN min 4 chiffres")));
                    return;
                  }
                  if (_pinController.text == _panicPinController.text) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Les PINs doivent être différents")));
                    return;
                  }

                  await ref.read(authControllerProvider).setup(
                    pin: _pinController.text,
                    panicPin: _panicPinController.text,
                    masterPass: _masterController.text,
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text("Initialiser & Chiffrer"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}