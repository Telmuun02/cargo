import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/parcel.dart';
import '../provider/parcel_provider.dart';
import '../core/formatters.dart';
import '../core/pricing.dart';
import '../core/validators.dart';
import 'submit_form.dart';

class WeightForm extends StatefulWidget {
  const WeightForm({super.key, required this.parcel});

  final Parcel parcel;

  @override
  State<WeightForm> createState() => _WeightFormState();
}

class _WeightFormState extends State<WeightForm> {
  late final _weight = TextEditingController(
    text: widget.parcel.weightKg?.toString(),
  );

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final messenger = ScaffoldMessenger.of(context);
    await context.read<ParcelProvider>().setWeight(
      widget.parcel,
      parseWeight(_weight.text)!,
    );
    messenger.showSnackBar(const SnackBar(content: Text('Жин хадгалагдлаа')));
  }

  @override
  Widget build(BuildContext context) {
    return SubmitForm(
      submitLabel: 'Жин хадгалах',
      onSubmit: _submit,
      fields: [
        TextFormField(
          controller: _weight,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Жин (кг)'),
          validator: validateWeight,
        ),
        ValueListenableBuilder(
          valueListenable: _weight,
          builder: (context, value, _) {
            final isValid = validateWeight(value.text) == null;
            final price = isValid
                ? formatPrice(calculatePrice(parseWeight(value.text)!))
                : '—';
            return Text('Бодогдох үнэ: $price');
          },
        ),
      ],
    );
  }
}
