import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../theme/app_theme.dart';
import '../models/emergency_profile.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = true;
  bool _isSaving = false;

  // Controllers
  final _nameCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _allergyCtrl = TextEditingController();
  final _medicationCtrl = TextEditingController();
  final _conditionCtrl = TextEditingController();

  String _selectedBloodGroup = '';
  List<String> _allergies = [];
  List<String> _medications = [];
  List<String> _conditions = [];
  List<EmergencyContact> _contacts = [];

  static const String _prefsKey = 'emergency_profile';

  static const List<String> _bloodGroups = [
    'A+', 'A−', 'B+', 'B−', 'AB+', 'AB−', 'O+', 'O−', 'Unknown',
  ];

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
        final profile = EmergencyProfile.fromJson(jsonDecode(json));
        _nameCtrl.text = profile.fullName;
        _dobCtrl.text = profile.dateOfBirth;
        _notesCtrl.text = profile.notes;
        setState(() {
          _selectedBloodGroup = profile.bloodGroup;
          _allergies = List.from(profile.allergies);
          _medications = List.from(profile.medications);
          _conditions = List.from(profile.conditions);
          _contacts = List.from(profile.contacts);
        });
      } catch (_) {}
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final profile = EmergencyProfile(
      fullName: _nameCtrl.text.trim(),
      bloodGroup: _selectedBloodGroup,
      dateOfBirth: _dobCtrl.text.trim(),
      allergies: _allergies,
      medications: _medications,
      conditions: _conditions,
      contacts: _contacts,
      notes: _notesCtrl.text.trim(),
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(profile.toJson()));
    setState(() => _isSaving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(children: [
            Icon(Icons.check_circle, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Profile saved'),
          ]),
          backgroundColor: AppTheme.safeGreen,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _addToList(List<String> list, TextEditingController ctrl) {
    final value = ctrl.text.trim();
    if (value.isEmpty) return;
    setState(() {
      list.add(value);
      ctrl.clear();
    });
  }

  void _addContact() {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final relationCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.navyMid,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20, right: 20, top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add Emergency Contact', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
            const SizedBox(height: 16),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Full name'),
              style: const TextStyle(color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: relationCtrl,
              decoration: const InputDecoration(labelText: 'Relation (e.g. Mother, Doctor)'),
              style: const TextStyle(color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone number'),
              style: const TextStyle(color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  if (nameCtrl.text.isNotEmpty && phoneCtrl.text.isNotEmpty) {
                    setState(() {
                      _contacts.add(EmergencyContact(
                        name: nameCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                        relation: relationCtrl.text.trim(),
                      ));
                    });
                    Navigator.pop(ctx);
                  }
                },
                child: const Text('Add Contact'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 10),
    child: Text(
      title,
      style: const TextStyle(
        color: AppTheme.textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.4,
      ),
    ),
  );

  Widget _chipList(List<String> items, VoidCallback Function(int) onRemove) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 4),
        child: Text('None added', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: items.asMap().entries.map((e) => Chip(
        label: Text(e.value, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13)),
        backgroundColor: AppTheme.navyLight,
        deleteIcon: const Icon(Icons.close, size: 14, color: AppTheme.textSecondary),
        onDeleted: onRemove(e.key),
        side: BorderSide.none,
        padding: const EdgeInsets.symmetric(horizontal: 4),
      )).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator(color: AppTheme.signalRed)));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Emergency Profile'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            // Profile notice
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.safeGreen.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.safeGreen.withOpacity(0.25)),
              ),
              child: const Row(children: [
                Icon(Icons.lock_outline, color: AppTheme.safeGreen, size: 16),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Stored only on your device. Never sent anywhere.',
                    style: TextStyle(color: AppTheme.safeGreen, fontSize: 13),
                  ),
                ),
              ]),
            ),

            _sectionHeader('BASIC INFO'),
            TextFormField(
              controller: _nameCtrl,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: (v) => (v == null || v.isEmpty) ? 'Name is required' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dobCtrl,
              style: const TextStyle(color: AppTheme.textPrimary),
              decoration: const InputDecoration(labelText: 'Date of birth (DD/MM/YYYY)', hintText: '01/01/1990'),
              keyboardType: TextInputType.datetime,
            ),

            _sectionHeader('BLOOD GROUP'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _bloodGroups.map((bg) {
                final selected = _selectedBloodGroup == bg;
                return GestureDetector(
                  onTap: () => setState(() => _selectedBloodGroup = bg),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? AppTheme.signalRed : AppTheme.navyMid,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected ? AppTheme.signalRed : AppTheme.navyLight,
                      ),
                    ),
                    child: Text(
                      bg,
                      style: TextStyle(
                        color: selected ? Colors.white : AppTheme.textSecondary,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                        fontSize: 14,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            _sectionHeader('ALLERGIES'),
            _chipList(_allergies, (i) => () => setState(() => _allergies.removeAt(i))),
            const SizedBox(height: 8),
            _addItemRow(_allergyCtrl, 'Add an allergy', () => _addToList(_allergies, _allergyCtrl)),

            _sectionHeader('MEDICATIONS'),
            _chipList(_medications, (i) => () => setState(() => _medications.removeAt(i))),
            const SizedBox(height: 8),
            _addItemRow(_medicationCtrl, 'Add a medication', () => _addToList(_medications, _medicationCtrl)),

            _sectionHeader('MEDICAL CONDITIONS'),
            _chipList(_conditions, (i) => () => setState(() => _conditions.removeAt(i))),
            const SizedBox(height: 8),
            _addItemRow(_conditionCtrl, 'Add a condition', () => _addToList(_conditions, _conditionCtrl)),

            _sectionHeader('EMERGENCY CONTACTS'),
            if (_contacts.isEmpty)
              const Text('No contacts added', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            ..._contacts.asMap().entries.map((e) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.navyMid,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.navyLight),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person, color: AppTheme.safeGreen, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.value.name, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 14)),
                        Text('${e.value.relation} · ${e.value.phone}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18, color: AppTheme.textSecondary),
                    onPressed: () => setState(() => _contacts.removeAt(e.key)),
                  ),
                ],
              ),
            )),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _addContact,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add contact'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.safeGreen,
                side: const BorderSide(color: AppTheme.safeGreen),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
              ),
            ),

            _sectionHeader('ADDITIONAL NOTES'),
            TextFormField(
              controller: _notesCtrl,
              style: const TextStyle(color: AppTheme.textPrimary),
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Any notes for first responders',
                alignLabelWithHint: true,
              ),
            ),

            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving ? null : _saveProfile,
                child: _isSaving
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('Save Profile'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _addItemRow(TextEditingController ctrl, String hint, VoidCallback onAdd) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: ctrl,
            style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            onSubmitted: (_) => onAdd(),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onAdd,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.navyLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.add, color: AppTheme.textPrimary, size: 20),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _dobCtrl.dispose();
    _notesCtrl.dispose();
    _allergyCtrl.dispose();
    _medicationCtrl.dispose();
    _conditionCtrl.dispose();
    super.dispose();
  }
}