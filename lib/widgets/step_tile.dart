import 'package:flutter/material.dart';
import '../models/emergency_profile.dart';
import '../theme/app_theme.dart';
import '../data/first_aid_data.dart';

class StepTile extends StatelessWidget {
  final int stepNumber;
  final FirstAidStep step;

  const StepTile({
    super.key,
    required this.stepNumber,
    required this.step,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step number badge
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.signalRed.withOpacity(0.15),
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.signalRed.withOpacity(0.4)),
            ),
            child: Center(
              child: Text(
                '$stepNumber',
                style: const TextStyle(
                  color: AppTheme.signalRed,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.instruction,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 14.5,
                    height: 1.5,
                  ),
                ),
                if (step.warning != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.amberWarn.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.amberWarn.withOpacity(0.3)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline, color: AppTheme.amberWarn, size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            step.warning!,
                            style: const TextStyle(
                              color: AppTheme.amberWarn,
                              fontSize: 13,
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}