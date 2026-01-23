import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../../providers/vault_provider.dart';
import '../../../data/models/password_entry.dart';
import '../../../core/utils/password_generator.dart';
import '../../widgets/custom_text_field.dart';

class AddEditScreen extends ConsumerStatefulWidget {
  final PasswordEntry? entry;
  const AddEditScreen({super.key, this.entry});

  @override
  ConsumerState<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends ConsumerState<AddEditScreen> {
  final _titleCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  String _category = 'Autre';
  bool _isFavorite = false;
  bool _isTemp = false;
  double _tempTTL = 1; // Heures
  double _strength = 0;
  bool _obscurePass = true;

  @override
  void initState() {
    super.initState();
    if (widget.entry != null) {
      final e = widget.entry!;
      _titleCtrl.text = e.title;
      _userCtrl.text = e.username;
      _passCtrl.text = e.password;
      _urlCtrl.text = e.url ?? '';
      _noteCtrl.text = e.notes ?? '';
      _category = e.category;
      _isFavorite = e.isFavorite;
      _updateStrength(e.password);
    }
    _passCtrl.addListener(() => _updateStrength(_passCtrl.text));
  }

  void _updateStrength(String pass) {
    setState(() {
      _strength = PasswordGenerator.calculateStrength(pass);
    });
  }

  void _generatePassword() {
    // Dialog ou bottom sheet simple pour la démo
    showModalBottomSheet(context: context, builder: (ctx) {
      double length = 12;
      bool useSym = true;
      bool useNum = true;
      return StatefulBuilder(builder: (context, setSheetState) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 300,
          child: Column(
            children: [
              const Text("Générateur", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Slider(
                value: length, min: 6, max: 32, divisions: 26,
                label: length.round().toString(),
                onChanged: (v) => setSheetState(() => length = v),
              ),
              Text("Longueur: ${length.round()}"),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  FilterChip(label: const Text("123"), selected: useNum, onSelected: (v) => setSheetState(() => useNum = v)),
                  FilterChip(label: const Text("#@!"), selected: useSym, onSelected: (v) => setSheetState(() => useSym = v)),
                ],
              ),
              const Spacer(),
              FilledButton(
                  onPressed: () {
                    final pass = PasswordGenerator.generate(
                        length: length.round(),
                        useUpper: true,
                        useLower: true,
                        useNumbers: useNum,
                        useSymbols: useSym
                    );
                    _passCtrl.text = pass;
                    Navigator.pop(context);
                  },
                  child: const Text("Générer")
              )
            ],
          ),
        );
      });
    });
  }

  void _save() {
    if (_titleCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Titre et mot de passe requis")));
      return;
    }

    final newEntry = PasswordEntry(
      id: widget.entry?.id ?? const Uuid().v4(),
      title: _titleCtrl.text,
      username: _userCtrl.text,
      password: _passCtrl.text,
      url: _urlCtrl.text,
      notes: _noteCtrl.text,
      category: _category,
      createdAt: widget.entry?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      isFavorite: _isFavorite,
      expiryDate: _isTemp ? DateTime.now().add(Duration(hours: _tempTTL.round())) : null,
    );

    if (widget.entry != null) {
      // Pour Hive, on doit conserver la clé de l'objet
      // Dans une implém plus propre, on ne recrée pas l'objet mais on modifie les champs.
      // Ici, hack rapide pour Hive :
      widget.entry!.title = newEntry.title;
      widget.entry!.username = newEntry.username;
      widget.entry!.password = newEntry.password;
      widget.entry!.url = newEntry.url;
      widget.entry!.notes = newEntry.notes;
      widget.entry!.category = newEntry.category;
      widget.entry!.isFavorite = newEntry.isFavorite;
      widget.entry!.updatedAt = DateTime.now();
      widget.entry!.expiryDate = newEntry.expiryDate;

      ref.read(vaultProvider.notifier).update(widget.entry!);
    } else {
      ref.read(vaultProvider.notifier).add(newEntry);
    }
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    Color strengthColor = Colors.red;
    if (_strength > 0.6) strengthColor = Colors.orange;
    if (_strength > 0.8) strengthColor = Colors.green;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entry != null ? "Modifier" : "Ajouter"),
        actions: [
          IconButton(icon: const Icon(Icons.check), onPressed: _save)
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CustomTextField(label: "Titre (ex: Google)", controller: _titleCtrl),
            CustomTextField(label: "Identifiant / Email", controller: _userCtrl),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: "Catégorie", border: OutlineInputBorder()),
              items: ["Autre", "Social", "Banque", "Travail", "Email"]
                  .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                    child: CustomTextField(
                      label: "Mot de passe",
                      controller: _passCtrl,
                      obscureText: _obscurePass,
                      suffixIcon: IconButton(
                        icon: Icon(_obscurePass ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _obscurePass = !_obscurePass),
                      ),
                    )
                ),
                IconButton(icon: const Icon(Icons.casino), onPressed: _generatePassword),
              ],
            ),
            LinearPercentIndicator(
              lineHeight: 8.0,
              percent: _strength,
              progressColor: strengthColor,
              barRadius: const Radius.circular(5),
            ),
            const SizedBox(height: 5),
            Text(
              _strength < 0.3 ? "Faible" : (_strength < 0.7 ? "Moyen" : "Fort"),
              style: TextStyle(color: strengthColor, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            CustomTextField(label: "URL", controller: _urlCtrl),
            CustomTextField(label: "Notes", controller: _noteCtrl, maxLines: 3),
            SwitchListTile(
              title: const Text("Favori"),
              value: _isFavorite,
              onChanged: (v) => setState(() => _isFavorite = v),
            ),
            SwitchListTile(
              title: const Text("Entrée temporaire (Auto-delete)"),
              subtitle: _isTemp ? Text("Expire dans ${_tempTTL.round()} heures") : null,
              value: _isTemp,
              onChanged: (v) => setState(() => _isTemp = v),
            ),
            if (_isTemp)
              Slider(
                min: 1, max: 24, divisions: 23,
                value: _tempTTL,
                label: "${_tempTTL.round()}h",
                onChanged: (v) => setState(() => _tempTTL = v),
              )
          ],
        ),
      ),
    );
  }
}