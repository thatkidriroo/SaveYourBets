import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/hive_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _hive = HiveService.instance;
  final _picker = ImagePicker();

  String? _profileImage;
  late TextEditingController _nameCtrl;
  late TextEditingController _userCtrl;

  @override
  void initState() {
    super.initState();
    _profileImage = _hive.getProfileImage();
    _nameCtrl = TextEditingController(text: _hive.getDisplayName());
    _userCtrl = TextEditingController(text: _hive.getUsername());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _userCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      await _hive.setProfileImage(picked.path);
      if (mounted) setState(() => _profileImage = picked.path);
    }
  }

  void _saveName() {
    _hive.setDisplayName(_nameCtrl.text.trim());
    _hive.setUsername(_userCtrl.text.trim());
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile saved'),
        backgroundColor: AppTheme.winGreen,
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Profile section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _pickImage,
                      child: Stack(
                        children: [
                          Container(
                            width: 80, height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppTheme.surfaceLight,
                              border: Border.all(color: AppTheme.border, width: 2),
                              image: _profileImage != null ? DecorationImage(
                                image: FileImage(File(_profileImage!)),
                                fit: BoxFit.cover,
                              ) : null,
                            ),
                            child: _profileImage == null
                                ? const Icon(Icons.person, size: 40, color: AppTheme.textSecondary)
                                : null,
                          ),
                          Positioned(
                            bottom: 0, right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppTheme.accent,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt, size: 16, color: Colors.black),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Display Name',
                        prefixIcon: Icon(Icons.person_outline, size: 18),
                      ),
                      style: const TextStyle(color: AppTheme.textPrimary),
                      onChanged: (_) => _saveName(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _userCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Username',
                        prefixIcon: Icon(Icons.alternate_email, size: 18),
                      ),
                      style: const TextStyle(color: AppTheme.textPrimary),
                      onChanged: (_) => _saveName(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // League preferences
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.tune, color: AppTheme.accent, size: 18),
                        SizedBox(width: 8),
                        Text('Preferred Leagues', style: TextStyle(
                          color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 15,
                        )),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Select leagues to show on the Matches page by default',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                    ),
                    const SizedBox(height: 8),
                    _buildLeagueChips(),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // App info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    const AppLogo(size: 36),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('SaveYourBets', style: TextStyle(
                          color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 15,
                        )),
                        const SizedBox(height: 2),
                        Text('Version 1.0.0', style: TextStyle(
                          color: AppTheme.textSecondary, fontSize: 12,
                        )),
                      ],
                    ),
                    const Spacer(),
                    const Icon(Icons.sports, color: AppTheme.textSecondary, size: 20),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeagueChips() {
    final leagues = [
      {'id': 39, 'name': 'Premier League'},
      {'id': 140, 'name': 'La Liga'},
      {'id': 135, 'name': 'Serie A'},
      {'id': 78, 'name': 'Bundesliga'},
      {'id': 61, 'name': 'Ligue 1'},
      {'id': 1, 'name': 'World Cup'},
      {'id': 10, 'name': 'Friendlies'},
    ];
    final selected = _hive.getSelectedLeagues();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: leagues.map((l) {
        final isSelected = selected.contains(l['id']);
        return ChoiceChip(
          label: Text(l['name'] as String, style: TextStyle(
            color: isSelected ? Colors.black : AppTheme.textSecondary,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          )),
          selected: isSelected,
          selectedColor: AppTheme.winGreen,
          backgroundColor: AppTheme.surfaceLight,
          side: BorderSide(color: isSelected ? AppTheme.winGreen : AppTheme.border),
          onSelected: (val) {
            final updated = List<int>.from(selected);
            if (val) {
              updated.add(l['id'] as int);
            } else {
              updated.remove(l['id']);
            }
            _hive.setSelectedLeagues(updated);
            setState(() {});
          },
        );
      }).toList(),
    );
  }
}
