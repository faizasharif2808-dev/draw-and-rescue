import 'package:flutter/material.dart';

import '../game/accessories.dart';
import '../services/audio.dart';
import '../services/progress.dart';
import 'home.dart';

class ClosetScreen extends StatefulWidget {
  const ClosetScreen({super.key});

  @override
  State<ClosetScreen> createState() => _ClosetScreenState();
}

class _ClosetScreenState extends State<ClosetScreen> {
  @override
  Widget build(BuildContext context) {
    return Backdrop(
      child: Column(
        children: [
          Row(
            children: [
              const BackButton(),
              const Spacer(),
              _badge(Icons.star, '${Progress.totalStars}'),
              const SizedBox(width: 16),
              _badge(Icons.monetization_on, '${Progress.coins}'),
              const SizedBox(width: 16),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  _title('Friends'),
                  _grid([
                    _friend('chick', 'Chick', 0),
                    _friend('duck', 'Duckling', 100),
                    _friend('bunny', 'Bunny', 200),
                  ]),
                  _title('Hats'),
                  _grid([
                    for (final (id, name, stars) in accessories)
                      _hat(id, name, stars: stars),
                    _hat('umbrella', 'Umbrella', coins: 150),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _badge(IconData icon, String text) => Chip(
    avatar: Icon(icon, color: Colors.amber.shade700),
    label: Text(text, style: const TextStyle(fontSize: 20)),
  );

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.all(8),
    child: Text(
      text,
      style: const TextStyle(fontSize: 26, color: Colors.indigo),
    ),
  );

  Widget _grid(List<Widget> cards) => Wrap(
    spacing: 12,
    runSpacing: 12,
    alignment: WrapAlignment.center,
    children: cards,
  );

  Widget _friend(String id, String name, int price) {
    final owned = price == 0 || Progress.owns(id);
    return _card(
      name: name,
      body: id,
      hat: 'none',
      selected: Progress.character == id,
      lockIcon: owned ? null : Icons.monetization_on,
      price: price,
      onTap: () async {
        if (!owned && !await Progress.buy(id, price)) {
          return _tell('You need $price coins');
        }
        await Progress.setCharacter(id);
        _refresh();
      },
    );
  }

  // Hats are unlocked with stars, or bought with coins.
  Widget _hat(String id, String name, {int stars = 0, int coins = 0}) {
    final owned = coins > 0
        ? Progress.owns(id)
        : Progress.totalStars >= stars;
    return _card(
      name: name,
      body: Progress.character,
      hat: id,
      selected: Progress.accessory == id,
      lockIcon: owned
          ? null
          : (coins > 0 ? Icons.monetization_on : Icons.star),
      price: coins > 0 ? coins : stars,
      onTap: () async {
        if (!owned) {
          if (coins == 0) return _tell('You need $stars stars');
          if (!await Progress.buy(id, coins)) {
            return _tell('You need $coins coins');
          }
        }
        await Progress.setAccessory(id);
        _refresh();
      },
    );
  }

  void _refresh() {
    Audio.play('draw.wav');
    if (mounted) setState(() {});
  }

  void _tell(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _card({
    required String name,
    required String body,
    required String hat,
    required bool selected,
    required IconData? lockIcon,
    required int price,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 130,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? Colors.green : Colors.orange,
            width: selected ? 6 : 3,
          ),
        ),
        child: Column(
          children: [
            // Room above the head so hats and the umbrella are visible.
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: SizedBox.square(
                dimension: 90,
                child: CustomPaint(
                  foregroundPainter: _HatPainter(hat),
                  child: Image.asset('assets/images/${body}_body.png'),
                ),
              ),
            ),
            Text(name, style: const TextStyle(fontSize: 18)),
            if (lockIcon == null)
              Icon(
                selected ? Icons.check_circle : Icons.lock_open,
                color: Colors.green,
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock, size: 16, color: Colors.grey),
                  const SizedBox(width: 6),
                  Icon(lockIcon, color: Colors.amber.shade700),
                  Text(' $price', style: const TextStyle(fontSize: 18)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _HatPainter extends CustomPainter {
  _HatPainter(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    // The picture is 0.9 game units wide and sits 0.06 above the body center.
    final unit = size.width / 0.9;
    canvas.translate(size.width / 2, size.height / 2 + 0.06 * unit);
    canvas.scale(unit);
    drawAccessory(canvas, id);
  }

  @override
  bool shouldRepaint(_HatPainter old) => old.id != id;
}
