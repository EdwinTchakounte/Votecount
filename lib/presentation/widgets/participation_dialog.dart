import 'package:flutter/material.dart';

class ParticipationDialog extends StatelessWidget {
  const ParticipationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Participer à l’élection'),
      content: const Text(
        'Souhaitez-vous participer en tant que candidat ou électeur ?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, 'electeur'),
          child: const Text('Électeur'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, 'candidat'),
          child: const Text('Candidat'),
        ),
      ],
    );
  }
}
