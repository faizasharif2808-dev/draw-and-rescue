import 'package:flutter/material.dart';

import '../services/progress.dart';
import 'home.dart';

class StickersScreen extends StatelessWidget {
  const StickersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const stickers = [
      ('Garden Hero', Icons.local_florist, Colors.green),
      ('Snow Hero', Icons.ac_unit, Colors.blue),
      ('Night Hero', Icons.nightlight, Colors.deepPurple),
    ];
    return Backdrop(
      child: SingleChildScrollView(
        child: Column(
          children: [
            const BackButton(),
            const Text(
              'My Stickers',
              style: TextStyle(fontSize: 36, color: Colors.indigo),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 20,
              runSpacing: 20,
              alignment: WrapAlignment.center,
              children: [
                for (final (i, (name, icon, color)) in stickers.indexed)
                  Column(
                    children: [
                      CircleAvatar(
                        radius: 55,
                        backgroundColor: Progress.worldDone(i)
                            ? color
                            : Colors.grey,
                        child: Icon(
                          Progress.worldDone(i) ? icon : Icons.lock,
                          size: 56,
                          color: Colors.white,
                        ),
                      ),
                      Text(name, style: const TextStyle(fontSize: 20)),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
