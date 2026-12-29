import 'package:flutter/material.dart';

class JmjHeading extends StatelessWidget {
  const JmjHeading({super.key, required this.receiveOnly});
  final bool receiveOnly;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        color: const Color(0xff081c35),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(children: [
          const Text('JMJ Sp. z o.o.',
              style: TextStyle(color: Color(0xffefbf5b), fontSize: 17,
                  fontWeight: FontWeight.bold)),
          Text(receiveOnly ? 'Otrzymuję pomoc' : 'JMJ Serwis',
              style: const TextStyle(color: Colors.white, fontSize: 15)),
        ]),
      );
}

class JmjHome extends StatefulWidget {
  const JmjHome({
    super.key,
    required this.receiving,
    required this.assisting,
    required this.footer,
  });

  final Widget receiving;
  final Widget assisting;
  final Widget footer;

  @override
  State<JmjHome> createState() => _JmjHomeState();
}

class _JmjHomeState extends State<JmjHome> {
  bool _assisting = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              ChoiceChip(
                label: const Text('Otrzymuję pomoc'),
                selected: !_assisting,
                onSelected: (_) => setState(() => _assisting = false),
              ),
              ChoiceChip(
                label: const Text('Udzielam pomocy'),
                selected: _assisting,
                onSelected: (_) => setState(() => _assisting = true),
              ),
            ],
          ),
        ),
        Expanded(
          child: IndexedStack(
            index: _assisting ? 1 : 0,
            children: [
              Align(alignment: Alignment.topCenter, child: widget.receiving),
              LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  child: SizedBox(
                    height: constraints.maxHeight < 520 ? 520 : constraints.maxHeight,
                    child: widget.assisting,
                  ),
                ),
              ),
            ],
          ),
        ),
        widget.footer,
      ],
    );
  }
}

class JmjTransferActions extends StatelessWidget {
  const JmjTransferActions({super.key, required this.onTransfer});

  final VoidCallback onTransfer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: onTransfer,
          icon: const Icon(Icons.upload_file),
          label: const Text('Prześlij pliki'),
        ),
        const SizedBox(height: 8),
        const Text(
          'Po połączeniu: skopiuj tekst lub plik u siebie (Ctrl+C), '
          'a następnie wklej go na pulpicie klienta (Ctrl+V).',
          style: TextStyle(fontSize: 13),
        ),
      ],
    );
  }
}
