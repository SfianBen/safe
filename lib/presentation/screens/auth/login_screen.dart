import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  String _input = "";
  bool _isError = false;

  void _onDigitPress(String digit) {
    setState(() {
      if (_input.length < 8) _input += digit;
      _isError = false;
    });
  }

  void _onDelete() {
    if (_input.isNotEmpty) {
      setState(() => _input = _input.substring(0, _input.length - 1));
    }
  }

  Future<void> _validate() async {
    final success = await ref.read(authControllerProvider).login(_input);
    if (!success) {
      setState(() {
        _isError = true;
        _input = "";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 60, color: Colors.teal),
            const SizedBox(height: 20),
            const Text("SafeVault", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            SizedBox(
              height: 50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(8, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    width: 15,
                    height: 15,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index < _input.length
                          ? (_isError ? Colors.red : Colors.teal)
                          : Colors.grey.withOpacity(0.3),
                    ),
                  );
                }),
              ),
            ).animate(target: _isError ? 1 : 0).shake(duration: 500.ms),
            const Spacer(),
            _buildKeypad(),
            const SizedBox(height: 20),
            TextButton(
              onPressed: () {
                // Logique pour ouvrir dialog mot de passe maître
                _showMasterPassDialog(context);
              },
              child: const Text("Utiliser le mot de passe maître"),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildKeypad() {
    return Column(
      children: [
        for (var i = 0; i < 3; i++)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var j = 1; j <= 3; j++) _keyBtn("${i * 3 + j}"),
            ],
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const SizedBox(width: 80), // spacer
            _keyBtn("0"),
            SizedBox(
              width: 80,
              height: 80,
              child: IconButton(
                icon: const Icon(Icons.backspace_outlined),
                onPressed: _onDelete,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: 200,
          child: FilledButton(
              onPressed: _validate,
              child: const Text("Déverrouiller")
          ),
        )
      ],
    );
  }

  Widget _keyBtn(String val) {
    return Container(
      margin: const EdgeInsets.all(10),
      width: 80,
      height: 80,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          shape: const CircleBorder(),
        ),
        onPressed: () => _onDigitPress(val),
        child: Text(val, style: const TextStyle(fontSize: 24)),
      ),
    );
  }

  void _showMasterPassDialog(BuildContext ctx) {
    final controller = TextEditingController();
    showDialog(
      context: ctx,
      builder: (c) => AlertDialog(
        title: const Text("Secours"),
        content: TextField(
          controller: controller,
          obscureText: true,
          decoration: const InputDecoration(labelText: "Mot de passe Maître"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text("Annuler")),
          TextButton(
              onPressed: () {
                Navigator.pop(c);
                ref.read(authControllerProvider).login(controller.text);
              },
              child: const Text("Valider")
          ),
        ],
      ),
    );
  }
}