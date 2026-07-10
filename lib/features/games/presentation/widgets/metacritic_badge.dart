import 'package:flutter/material.dart';

/// Small colored badge for a Metacritic score, mimicking Metacritic's own
/// green/yellow/red convention so users get an at-a-glance read of quality.
class MetacriticBadge extends StatelessWidget {
  final double? score;

  const MetacriticBadge({super.key, required this.score});

  Color _colorFor(double s) {
    if (s >= 75) return Colors.green.shade600;
    if (s >= 50) return Colors.amber.shade700;
    return Colors.red.shade600;
  }

  @override
  Widget build(BuildContext context) {
    if (score == null) {
      return Text(
        'No Metacritic score',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
      );
    }
    final color = _colorFor(score!);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
      child: Text(
        score!.toInt().toString(),
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}
