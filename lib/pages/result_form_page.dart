import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app_store.dart';
import '../test_result.dart';
import '../theme.dart';
import '../widgets/paper.dart';

class ResultFormPage extends StatefulWidget {
  const ResultFormPage({super.key, required this.store, this.editing});

  final AppStore store;

  /// Catatan yang diubah, atau null untuk catatan baru.
  final TestResult? editing;

  @override
  State<ResultFormPage> createState() => _ResultFormPageState();
}

class _ResultFormPageState extends State<ResultFormPage> {
  final _form = GlobalKey<FormState>();
  late final _scores = {
    for (final section in Section.values)
      section: TextEditingController(
        text: widget.editing?.scores[section]?.toString(),
      ),
  };
  late DateTime _date =
      widget.editing?.date ?? DateUtils.dateOnly(DateTime.now());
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
    final result = _result!;
    final editing = widget.editing;
    await _run(
      () => editing == null
          ? widget.store.add(result)
          : widget.store.replace(editing, result),
    );
  }

  Future<void> _delete(TestResult result) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!await _run(() => widget.store.remove(result))) return;
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Catatan dihapus.'),
        persist: false,
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: 'Batal',
          onPressed: () async {
            try {
              await widget.store.add(result);
            } catch (_) {
              messenger.showSnackBar(
                const SnackBar(content: Text('Gagal mengembalikan catatan.')),
              );
            }
          },
        ),
      ),
    );
  }

  /// Menutup halaman bila perubahan tersimpan. Bila gagal, isian tetap ada.
  Future<bool> _run(Future<void> Function() change) async {
    setState(() => _saving = true);
    try {
      await change();
      if (mounted) Navigator.pop(context);
      return true;
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan. Coba lagi.')),
        );
      }
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = _result?.total;
    final editing = widget.editing;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing == null ? 'Catat tes' : 'Ubah catatan'),
        actions: [
          if (editing != null)
            IconButton(
              onPressed: _saving ? null : () => _delete(editing),
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Hapus catatan',
            ),
        ],
      ),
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
                  padding: const EdgeInsets.only(top: 20),
                  child: TextFormField(
                    controller: controller,
                    decoration: InputDecoration(
                      labelText: section.label,
                      helperText: '${Section.min} sampai ${section.max}',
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
              Paper(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        total == null
                            ? 'Isi ketiga nilai untuk melihat total.'
                            : 'Total skor',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (total != null)
                      Text('$total', style: scoreStyle.copyWith(fontSize: 32)),
                  ],
                ),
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
