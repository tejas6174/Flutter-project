import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../data/first_aid_data.dart';
import '../widgets/first_aid_card.dart';
import '../widgets/step_tile.dart';

class FirstAidScreen extends StatelessWidget {
  const FirstAidScreen({super.key});

  Future<void> _callEmergency() async {
    final uri = Uri(scheme: 'tel', path: '112');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Text('First', style: TextStyle(color: AppTheme.textPrimary)),
            Text('Aid+', style: TextStyle(color: AppTheme.signalRed, fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: _callEmergency,
              icon: const Icon(Icons.call, size: 18, color: Colors.white),
              label: const Text('112', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              style: TextButton.styleFrom(
                backgroundColor: AppTheme.signalRed,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        children: [
          // Header banner
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.signalRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.signalRed.withOpacity(0.25)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: AppTheme.signalRed, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'These guides are for guidance only. Always call emergency services first.',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          ...firstAidGuides.map((guide) => FirstAidCard(
            guide: guide,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => GuideDetailScreen(guide: guide),
              ),
            ),
          )),
        ],
      ),
    );
  }
}

class GuideDetailScreen extends StatelessWidget {
  final FirstAidGuide guide;

  const GuideDetailScreen({super.key, required this.guide});

  Future<void> _callEmergency() async {
    final uri = Uri(scheme: 'tel', path: '112');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${guide.emoji}  ${guide.title}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // When to call banner
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.signalRed.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.signalRed.withOpacity(0.3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.phone_in_talk, color: AppTheme.signalRed, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('When to call', style: TextStyle(color: AppTheme.signalRed, fontWeight: FontWeight.w700, fontSize: 13)),
                      const SizedBox(height: 2),
                      Text(guide.callEmergency, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13.5, height: 1.4)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Critical warning if any
          if (guide.criticalWarning != null) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.amberWarn.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.amberWarn.withOpacity(0.35)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppTheme.amberWarn, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(guide.criticalWarning!, style: const TextStyle(color: AppTheme.amberWarn, fontSize: 13.5, height: 1.4)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Steps label
          const Padding(
            padding: EdgeInsets.only(bottom: 14),
            child: Text(
              'STEP BY STEP',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
          ),

          // Steps
          ...guide.steps.asMap().entries.map((entry) =>
              StepTile(stepNumber: entry.key + 1, step: entry.value)
          ),

          const SizedBox(height: 28),

          // Emergency call button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _callEmergency,
              icon: const Icon(Icons.call),
              label: const Text('Call Emergency Services (112)'),
            ),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'This guide is for emergency reference only.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}