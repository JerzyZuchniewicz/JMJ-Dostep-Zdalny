import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../../jmj_build_info.dart';

class JmjSourceLink extends StatelessWidget {
  const JmjSourceLink({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (jmjSourceUrl.isEmpty) return const SizedBox.shrink();
    return TextButton(
      style: compact
          ? TextButton.styleFrom(
              foregroundColor: Theme.of(context).textTheme.bodySmall?.color,
              textStyle: const TextStyle(fontSize: 11),
            )
          : null,
      onPressed: () async {
        var opened = false;
        try {
          opened = await launchUrlString(jmjSourceUrl);
        } on PlatformException {
          // Keep the address accessible when Windows cannot open a browser.
        }
        if (!opened && context.mounted) {
          showDialog<void>(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Kod źródłowy — AGPL-3.0'),
              content: const SelectableText(jmjSourceUrl),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Zamknij'),
                ),
              ],
            ),
          );
        }
      },
      child: const Text('Kod źródłowy tej wersji · AGPL-3.0'),
    );
  }
}
