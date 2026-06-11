import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:ui' as ui;
import '../theme/app_theme.dart';
import '../models/emergency_profile.dart';

class QrScreen extends StatefulWidget {
  const QrScreen({super.key});

  @override
  State<QrScreen> createState() => _QrScreenState();
}

class _QrScreenState extends State<QrScreen> {
  EmergencyProfile _profile = EmergencyProfile.empty();
  bool _isLoading = true;
  final GlobalKey _qrKey = GlobalKey();

  static const String _prefsKey = 'emergency_profile';

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_prefsKey);
    if (json != null) {
      try {
        _profile = EmergencyProfile.fromJson(jsonDecode(json));
      } catch (_) {
        _profile = EmergencyProfile.empty();
      }
    }
    setState(() => _isLoading = false);
  }

  Future<void> _captureAndShare() async {
    try {
      final boundary = _qrKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      if (!mounted) return;

      // For now, we'll just show a success message
      // In a real app, you'd use share_plus package to share the image
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(children: [
            Icon(Icons.check_circle, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('QR code ready to share'),
          ]),
          backgroundColor: AppTheme.safeGreen,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Error generating QR code'),
          backgroundColor: AppTheme.signalRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppTheme.signalRed),
        ),
      );
    }

    final hasProfile = !_profile.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Emergency QR Card'),
      ),
      body: hasProfile
          ? _buildQrView()
          : _buildEmptyState(),
    );
  }

  Widget _buildQrView() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      children: [
        // Profile summary card
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.cardSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.navyLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.person, color: AppTheme.safeGreen, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _profile.fullName.isNotEmpty
                              ? _profile.fullName
                              : 'No name set',
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        if (_profile.dateOfBirth.isNotEmpty)
                          Text(
                            'DOB: ${_profile.dateOfBirth}',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (_profile.bloodGroup.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.signalRed.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: AppTheme.signalRed.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Text(
                        _profile.bloodGroup,
                        style: const TextStyle(
                          color: AppTheme.signalRed,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                ],
              ),
              if (_profile.allergies.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Text(
                  'Allergies',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: _profile.allergies
                      .map((a) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.amberWarn.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      a,
                      style: const TextStyle(
                        color: AppTheme.amberWarn,
                        fontSize: 12,
                      ),
                    ),
                  ))
                      .toList(),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Instructions for scanners
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.safeGreen.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.safeGreen.withValues(alpha: 0.25)),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: AppTheme.safeGreen, size: 16),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Set this as your lock screen or home screen wallpaper so first responders can scan it in an emergency.',
                  style: TextStyle(
                    color: AppTheme.safeGreen,
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // QR Code Section
        Center(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: RepaintBoundary(
              key: _qrKey,
              child: QrImageView(
                data: _profile.toQrString(),
                version: QrVersions.auto,
                size: 260,
                errorCorrectionLevel: QrErrorCorrectLevel.H,
                embeddedImage: null,
                embeddedImageStyle: const QrEmbeddedImageStyle(
                  size: Size(80, 80),
                ),
                backgroundColor: Colors.white,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: Color(0xFF0D1B2A),
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: Color(0xFF0D1B2A),
                ),
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // Info text
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.navyMid,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'QR Information Encoded:',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              _buildInfoItem('Name', _profile.fullName.isNotEmpty ? _profile.fullName : '—'),
              _buildInfoItem('Blood Group', _profile.bloodGroup.isNotEmpty ? _profile.bloodGroup : '—'),
              _buildInfoItem('DOB', _profile.dateOfBirth.isNotEmpty ? _profile.dateOfBirth : '—'),
              _buildInfoItem(
                'Allergies',
                _profile.allergies.isNotEmpty ? _profile.allergies.join(', ') : '—',
              ),
              _buildInfoItem(
                'Medications',
                _profile.medications.isNotEmpty ? _profile.medications.join(', ') : '—',
              ),
              _buildInfoItem(
                'Conditions',
                _profile.conditions.isNotEmpty ? _profile.conditions.join(', ') : '—',
              ),
              _buildInfoItem(
                'Emergency Contacts',
                _profile.contacts.isNotEmpty
                    ? _profile.contacts.map((c) => '${c.name} (${c.relation})').join('; ')
                    : '—',
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Action buttons
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _captureAndShare,
            icon: const Icon(Icons.share),
            label: const Text('Share QR Code'),
          ),
        ),

        const SizedBox(height: 10),

        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              // Navigate back to profile to edit
              DefaultTabController.of(context).animateTo(1);
            },
            icon: const Icon(Icons.edit),
            label: const Text('Edit Profile'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.textSecondary,
              side: const BorderSide(color: AppTheme.navyLight),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ),

        const SizedBox(height: 24),

        // Scanner instructions
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.navyMid,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.navyLight),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'For First Responders:',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '1. Open your phone camera\n'
                    '2. Point at the QR code\n'
                    '3. Tap the notification to view full profile\n\n'
                    'This profile contains critical medical information.',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 12,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.navyLight,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(
                  Icons.qr_code_2,
                  size: 40,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'No Profile Created',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Create your emergency profile first to generate a QR code.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () {
                // This assumes you're in a TabBar context
                // Or you can use Navigator to go to profile screen
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Go to "My Profile" tab to create your emergency profile'),
                  ),
                );
              },
              icon: const Icon(Icons.person_add),
              label: const Text('Go to Profile'),
            ),
          ],
        ),
      ),
    );
  }
}