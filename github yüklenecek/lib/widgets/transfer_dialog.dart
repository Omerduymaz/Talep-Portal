import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/details_model.dart';

class TransferDialog extends StatefulWidget {
  const TransferDialog({super.key});

  @override
  State<TransferDialog> createState() => _TransferDialogState();
}

class _TransferDialogState extends State<TransferDialog> {
  DateTime? _transferDateTime;
  final _controller = TextEditingController();

  void _kaydet() {
    if (_transferDateTime != null) {
      final transferDetails = TransferDetails(transferDateTime: _transferDateTime!);
      Navigator.of(context).pop(transferDetails);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Havaalanı Transfer Saati'),
      content: TextFormField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Transfer Tarih ve Saati',
          suffixIcon: Icon(Icons.calendar_today),
        ),
        readOnly: true,
        onTap: () async {
          DateTime? pickedDate = await showDatePicker( context: context, initialDate: DateTime.now(), firstDate: DateTime.now().subtract(const Duration(days: 365)), lastDate: DateTime.now().add(const Duration(days: 365)), );
          if (pickedDate != null) {
            TimeOfDay? pickedTime = await showTimePicker( context: context, initialTime: TimeOfDay.fromDateTime(DateTime.now()), );
            if (pickedTime != null) {
              final DateTime finalDateTime = DateTime( pickedDate.year, pickedDate.month, pickedDate.day, pickedTime.hour, pickedTime.minute, );
              setState(() {
                _transferDateTime = finalDateTime;
                _controller.text = DateFormat('dd/MM/yyyy HH:mm').format(finalDateTime);
              });
            }
          }
        },
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Vazgeç')),
        ElevatedButton(onPressed: _kaydet, child: const Text('Kaydet')),
      ],
    );
  }
}