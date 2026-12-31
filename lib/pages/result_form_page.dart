import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../result_store.dart';
import '../test_result.dart';

class ResultFormPage extends StatefulWidget {
  const ResultFormPage({super.key, required this.store});

  final ResultStore store;

  @override
  State<ResultFormPage> createState() => _ResultFormPageState();
}

class _ResultFormPageState extends State<ResultFormPage> {
  final _form = GlobalKey<FormState>();
  final _scores = {
    for (final section in Section.values) section: TextEditingController(),
  };
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  bool _saving = false;

  @override
  void dispose() {
    for (final controller in _scores.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Null selama masih ada nilai yang kosong atau di luar rentang.
  TestResult? get _result {
    final scores = {
      for (final MapEntry(key: section, value: controller) in _scores.entries)
        section: int.tryParse(controller.text) ?? 0,
    };
    if (scores.entries.any((e) => !e.key.accepts(e.value))) return null;
    return TestResult(date: _date, scores: scores);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await widget.store.add(_result!);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = _result?.total;
    return Scaffold(
      appBar: AppBar(title: const Text('Catat tes')),
      body: Form(
        key: _form,
        // Bukan ListView: kolom yang tergulir keluar layar harus tetap divalidasi
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today),
                title: const Text('Tanggal tes'),
                subtitle: Text(
                  MaterialLocalizations.of(context).formatFullDate(_date),
                ),
                trailing: const Icon(Icons.edit_outlined),
                onTap: _pickDate,
              ),
              for (final MapEntry(key: section, value: controller)
                  in _scores.entries)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: TextFormField(
                    controller: controller,
                    decoration: InputDecoration(
                      labelText: section.label,
                      helperText: '${Section.min} sampai ${section.max}',
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(2),
                    ],
                    textInputAction: section == Section.values.last
                        ? TextInputAction.done
                        : TextInputAction.next,
                    autovalidateMode: AutovalidateMode.onUnfocus,
                    validator: (text) =>
                        section.accepts(int.tryParse(text ?? '') ?? 0)
                        ? null
                        : 'Isi angka ${Section.min} sampai ${section.max}',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              const SizedBox(height: 24),
              Text(
                total == null
                    ? 'Isi ketiga nilai untuk melihat total.'
                    : 'Total skor: $total',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
