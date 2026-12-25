import 'package:flutter/material.dart';

/// Circular progress ring displaying today's completed learning decisions.
class DailyGoalRing extends StatelessWidget {
  const DailyGoalRing({
    super.key,
    required this.completed,
    required this.goal,
    required this.progress,
  });

  final int completed;
  final int goal;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 78,
      height: 78,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 74,
            height: 74,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 7,
              backgroundColor: Colors.white.withAlpha(55),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$completed/$goal',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              Text(
                'today',
                style: TextStyle(
                  color: Colors.white.withAlpha(215),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
