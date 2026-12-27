import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/parcel.dart';
import '../provider/parcel_provider.dart';
import '../core/validators.dart';
import '../widgets/submit_form.dart';

class ParcelFormScreen extends StatefulWidget {
  const ParcelFormScreen({super.key, this.parcelId});

  final String? parcelId;

  @override
  State<ParcelFormScreen> createState() => _ParcelFormScreenState();
}

class _ParcelFormScreenState extends State<ParcelFormScreen> {
  late final Parcel? _parcel;
  late final TextEditingController _trackCode;
  late final TextEditingController _description;

  bool get _isEditing => widget.parcelId != null;

  @override
  void initState() {
    super.initState();
    final id = widget.parcelId;
    _parcel = id == null ? null : context.read<ParcelProvider>().findById(id);
    _trackCode = TextEditingController(text: _parcel?.trackCode);
    _description = TextEditingController(text: _parcel?.description);
  }

  @override
  void dispose() {
    _trackCode.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final provider = context.read<ParcelProvider>();
    final parcel = _parcel;
    if (parcel == null) {
      await provider.add(
        trackCode: _trackCode.text,
        description: _description.text,
      );
    } else {
      await provider.edit(
        parcel,
        trackCode: _trackCode.text,
        description: _description.text,
      );
    }
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Ачаа засах' : 'Ачаа нэмэх')),
      body: _isEditing && _parcel == null
          ? const Center(child: Text('Ачаа олдсонгүй'))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: SubmitForm(
                submitLabel: 'Хадгалах',
                onSubmit: _submit,
                fields: [
                  TextFormField(
                    controller: _trackCode,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(labelText: 'Трак код'),
                    validator: validateTrackCode,
                  ),
                  TextFormField(
                    controller: _description,
                    decoration: const InputDecoration(
                      labelText: 'Барааны тайлбар',
                    ),
                    validator: (value) =>
                        validateRequired(value, 'Барааны тайлбар'),
                  ),
                ],
              ),
            ),
    );
  }
}
