import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/services/localization_service.dart';
import '../../core/theme/app_theme.dart';
import 'screens/board_book_settings_screen.dart';
import 'screens/bubble_pop_settings_screen.dart';
import 'screens/sound_match_settings_screen.dart';
import 'screens/starry_sky_settings_screen.dart';
import 'screens/musical_raindrops_settings_screen.dart';
import 'screens/baby_piano_settings_screen.dart';
import 'screens/content_manager_screen.dart';
import 'widgets/settings_shared_widgets.dart';

class ParentMenuDialog extends ConsumerWidget {
  const ParentMenuDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const _ParentMenuHub();
  }
}

class _ParentMenuHub extends ConsumerStatefulWidget {
  const _ParentMenuHub();

  @override
  ConsumerState<_ParentMenuHub> createState() => _ParentMenuHubState();
}

class _ParentMenuHubState extends ConsumerState<_ParentMenuHub> {
  late TextEditingController _nameController;
  late double _musicVol;
  late double _voiceVol;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsServiceProvider);
    _nameController = TextEditingController(text: settings.childName);
    _musicVol = settings.musicVolume;
    _voiceVol = settings.voiceVolume;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsServiceProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Parent Settings',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView(
        children: [
          // ── Section: Child Profile ──
          const SectionHeader(label: 'Child Profile'),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nickname',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    hintText: 'Enter name...',
                    filled: true,
                    fillColor: Colors.grey.shade50,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (val) => settings.setChildName(val),
                ),
                const Divider(height: 24, thickness: 1, color: Color(0xFFF1F5F9)),
                Row(
                  children: [
                    const Text(
                      'Learning Age',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      settings.childAge >= 5 ? '5+ Years' : '${settings.childAge} Years',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.softSky,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Content across all modules adapts to show age-appropriate cards.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.black45,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [1, 2, 3, 4, 5].map((age) {
                    final isSelected = settings.childAge == age;
                    final label = age >= 5 ? '5+' : '$age';
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () async {
                            if (settings.isVibrationEnabled) {
                              HapticFeedback.selectionClick();
                            }
                            await settings.setChildAge(age);
                            ref.read(childAgeProvider.notifier).state = age;
                            if (mounted) setState(() {});
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.goldenSunbeam
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFD97706)
                                    : Colors.grey.shade200,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  label,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isSelected
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: isSelected
                                        ? const Color(0xFF5A3A00)
                                        : Colors.black87,
                                  ),
                                ),
                                Text(
                                  age == 1
                                      ? 'Baby'
                                      : age == 2
                                          ? 'Toddler'
                                          : age == 3
                                              ? 'Pre-K'
                                              : age == 4
                                                  ? 'Kinder'
                                                  : 'All',
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? const Color(0xFF5A3A00)
                                        : Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // ── Section: Apps & Games ──
          const SectionHeader(label: 'Apps & Games'),
          SettingsTile(
            icon: Icons.library_books_rounded,
            iconColor: AppColors.nurseryPalette[1],
            title: 'Board Book Settings',
            subtitle: 'Configure cards, categories, and view stats',
            onTap:
                () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const BoardBookSettingsScreen(),
                  ),
                ),
          ),
          SettingsTile(
            icon: Icons.music_note_rounded,
            iconColor: Colors.teal,
            title: 'Sound Match Settings',
            subtitle: 'Customize difficulty and game options',
            onTap:
                () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const SoundMatchSettingsScreen(),
                  ),
                ),
          ),

          SettingsTile(
            icon: Icons.bubble_chart_rounded,
            iconColor: Colors.blueAccent,
            title: 'Pop the Bubbles Settings',
            subtitle: 'Customize letters, numbers, and speed',
            onTap:
                () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const BubblePopSettingsScreen(),
                  ),
                ),
          ),
          SettingsTile(
            icon: Icons.auto_awesome_rounded,
            iconColor: AppColors.softLavender,
            title: 'Starry Sky Settings',
            subtitle: 'Customize shapes, colors, and drift speed',
            onTap:
                () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const StarrySkySettingsScreen(),
                  ),
                ),
          ),
          SettingsTile(
            icon: Icons.water_drop_rounded,
            iconColor: AppColors.softSky,
            title: 'Musical Raindrops Settings',
            subtitle: 'Customize voice mode, density, and rain sound',
            onTap:
                () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const MusicalRaindropsSettingsScreen(),
                  ),
                ),
          ),
          SettingsTile(
            icon: Icons.piano_rounded,
            iconColor: AppColors.softCoral,
            title: 'Baby Piano Settings',
            subtitle: 'Customize scale, key labels, and instrument mode',
            onTap:
                () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const BabyPianoSettingsScreen(),
                  ),
                ),
          ),
          SettingsTile(
            icon: Icons.photo_library_rounded,
            iconColor: AppColors.nurseryPalette[0],
            title: 'Object & Image Manager',
            subtitle: 'Approve, reject, or edit age of each image',
            onTap:
                () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ContentManagerScreen(),
                  ),
                ),
          ),

          // ── Section: Global Audio ──
          const SectionHeader(label: 'Global Audio'),
          SettingsTile(
            icon: Icons.translate_rounded,
            iconColor: AppColors.nurseryPalette[3],
            title: 'Language & Speech',
            subtitle: 'Offline voice & object names',
            trailing: DropdownButton<String>(
              value: LocalizationService.instance
                  .languageByCode(ref.watch(appLanguageProvider))
                  .code,
              underline: const SizedBox.shrink(),
              items: LocalizationService.instance.languages
                  .map(
                    (lang) => DropdownMenuItem<String>(
                      value: lang.code,
                      child: Text(lang.nativeName),
                    ),
                  )
                  .toList(),
              onChanged: (code) async {
                if (code == null) return;
                final messenger = ScaffoldMessenger.of(context);
                final lang = LocalizationService.instance.languageByCode(code);
                await settings.setAppLanguageCode(lang.code);
                ref.read(appLanguageProvider.notifier).state = lang.code;
                final voice = ref.read(voiceEngineProvider);
                final available = await voice.isLanguageAvailable(lang.locale);
                await voice.setLanguage(lang.locale);
                if (available) {
                  await voice.speak(lang.nativeName);
                } else {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        '${lang.name} text enabled. Install ${lang.name} TTS voice in device settings if speech is silent.',
                      ),
                    ),
                  );
                }
                if (mounted) setState(() {});
              },
            ),
          ),
          SettingsTile(
            icon: Icons.volume_up_rounded,
            iconColor: AppColors.nurseryPalette[2],
            title: 'Sound Effects & Voice',
            subtitle: 'Play voice clips and animal sounds on tap',
            trailing: Switch(
              value: settings.isSoundEnabled,
              activeColor: AppColors.nurseryPalette[2],
              onChanged: (val) async {
                await settings.setSoundEnabled(val);
                setState(() {});
              },
            ),
          ),
          SettingsTile(
            icon: Icons.music_note_rounded,
            iconColor: AppColors.nurseryPalette[4],
            title: 'Background Music',
            subtitle: 'Soft piano music while exploring',
            trailing: Switch(
              value: settings.isMusicEnabled,
              activeColor: AppColors.nurseryPalette[4],
              onChanged: (val) async {
                await settings.setMusicEnabled(val);
                ref.read(audioServiceProvider).updateBgmState(val);
                setState(() {});
              },
            ),
          ),

          const SubSectionHeader(label: 'Volume Master Control'),
          VolumeSliderTile(
            icon: Icons.music_note_rounded,
            label: 'Background Music',
            value: _musicVol,
            onChanged: (val) {
              setState(() => _musicVol = val);
              ref.read(audioServiceProvider).updateBgmVolume(val);
            },
            onChangeEnd: (val) => settings.setMusicVolume(val),
          ),
          VolumeSliderTile(
            icon: Icons.record_voice_over_rounded,
            label: 'Voice & Sounds',
            value: _voiceVol,
            onChanged: (val) => setState(() => _voiceVol = val),
            onChangeEnd: (val) => settings.setVoiceVolume(val),
          ),

          // ── Section: Safety & Limits ──
          const SectionHeader(label: 'Safety & Limits'),
          SettingsTile(
            icon: Icons.timer_rounded,
            iconColor: Colors.deepOrange,
            title: 'Daily Screen Time',
            subtitle: 'Used: ${settings.minutesUsedToday} min today',
            trailing: DropdownButton<int>(
              value: settings.screenTimeLimitMinutes,
              underline: const SizedBox.shrink(),
              items: [
                const DropdownMenuItem(value: 0, child: Text('Off')),
                const DropdownMenuItem(value: 15, child: Text('15 min')),
                const DropdownMenuItem(value: 30, child: Text('30 min')),
                const DropdownMenuItem(value: 60, child: Text('60 min')),
              ],
              onChanged: (val) async {
                if (val != null) {
                  await settings.setScreenTimeLimitMinutes(val);
                  setState(() {});
                }
              },
            ),
          ),

          // ── Section: Data Management ──
          const SectionHeader(label: 'Data Management'),
          SettingsTile(
            icon: Icons.delete_forever_rounded,
            iconColor: Colors.redAccent,
            title: 'Reset All Progress',
            subtitle: 'Clear stars, points, and celebrations',
            trailing: TextButton(
              onPressed: () => _showResetConfirmation(context, ref),
              child: const Text(
                'RESET',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // ── Section: About ──
          const SectionHeader(label: 'About'),
          const SettingsTile(
            icon: Icons.info_outline_rounded,
            iconColor: Colors.grey,
            title: 'TrueTouch',
            subtitle: 'Version 1.0.0 (Beta)',
          ),
          const SizedBox(height: 60),
        ],
      ),
    );
  }

  Future<void> _showResetConfirmation(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Reset All Progress?'),
            content: const Text(
              'This will permanently delete all exploration data. This cannot be undone.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('CANCEL'),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('RESET EVERYTHING'),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      await ref.read(progressServiceProvider).resetAll();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All progress has been reset.')),
        );
      }
    }
  }
}
