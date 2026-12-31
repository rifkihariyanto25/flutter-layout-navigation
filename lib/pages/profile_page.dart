import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_store.dart';
import '../profile.dart';
import '../test_result.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.store});

  final AppStore store;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.store.profile.name);
  late final _target = TextEditingController(
    text: widget.store.profile.target?.toString(),
  );
  late DateTime? _examDate = widget.store.profile.examDate;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final current = _examDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current == null || current.isBefore(today) ? today : current,
      firstDate: today,
      lastDate: DateTime(today.year + 5, 12, 31),
    );
    if (picked != null) setState(() => _examDate = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await widget.store.saveProfile(
        Profile(
          name: _name.text.trim(),
          target: int.tryParse(_target.text),
          examDate: _examDate,
        ),
      );
      messenger.showSnackBar(const SnackBar(content: Text('Profil disimpan.')));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final examDate = _examDate;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 50,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _target,
                decoration: const InputDecoration(
                  labelText: 'Target skor',
                  helperText:
                      '${TestResult.minTotal} sampai ${TestResult.maxTotal}',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(3),
                ],
                autovalidateMode: AutovalidateMode.onUnfocus,
                validator: (text) =>
                    text!.isEmpty || Profile.acceptsTarget(int.parse(text))
                    ? null
                    : 'Isi angka ${TestResult.minTotal} sampai '
                          '${TestResult.maxTotal}, atau kosongkan',
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event),
                title: const Text('Tanggal ujian'),
                subtitle: Text(
                  examDate == null
                      ? 'Belum diisi'
                      : MaterialLocalizations.of(context)
                            .formatFullDate(examDate),
                ),
                trailing: examDate == null
                    ? const Icon(Icons.edit_outlined)
                    : IconButton(
                        onPressed: () => setState(() => _examDate = null),
                        icon: const Icon(Icons.close),
                        tooltip: 'Kosongkan tanggal ujian',
                      ),
                onTap: _pickDate,
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _save, child: const Text('Simpan')),
            ],
          ),
        ),
      ),
    );
  }
}
