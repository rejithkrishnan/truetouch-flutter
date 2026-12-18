import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/services/settings_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../starry_sky/providers/starry_sky_provider.dart';
import '../widgets/settings_shared_widgets.dart';

class StarrySkySettingsScreen extends ConsumerStatefulWidget {
  const StarrySkySettingsScreen({super.key});

  @override
  ConsumerState<StarrySkySettingsScreen> createState() =>
      _StarrySkySettingsScreenState();
}

class _StarrySkySettingsScreenState
    extends ConsumerState<StarrySkySettingsScreen> {
  late double _speed;

  @override
  void initState() {
    super.initState();
    _speed = ref.read(settingsServiceProvider).starrySkySpeed;
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsServiceProvider);

    return Scaffold(
      backgroundColor: AppColors.splash,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.titleText),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Starry Sky Settings',
          style: TextStyle(
            color: AppColors.titleText,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SectionHeader(label: 'Learning Options'),
          SettingsTile(
            icon: Icons.record_voice_over_rounded,
            iconColor: AppColors.goldenSunbeam,
            title: 'Voice Announcement',
            subtitle: switch (settings.starrySkySpeakMode) {
              StarrySkySpeakMode.color => 'Says color name only (e.g. "Yellow")',
              StarrySkySpeakMode.shape => 'Says shape name only (e.g. "Star")',
              StarrySkySpeakMode.both =>
                'Says both color & shape (e.g. "Yellow Star")',
              StarrySkySpeakMode.none => 'Chimes & sparkles only, no voice',
            },
            trailing: DropdownButton<StarrySkySpeakMode>(
              value: settings.starrySkySpeakMode,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(
                  value: StarrySkySpeakMode.color,
                  child: Text('Color'),
                ),
                DropdownMenuItem(
                  value: StarrySkySpeakMode.shape,
                  child: Text('Shape'),
                ),
                DropdownMenuItem(
                  value: StarrySkySpeakMode.both,
                  child: Text('Both'),
                ),
                DropdownMenuItem(
                  value: StarrySkySpeakMode.none,
                  child: Text('None'),
                ),
              ],
              onChanged: (val) async {
                if (val != null) {
                  await settings.setStarrySkySpeakMode(val);
                  ref.read(starrySkySettingsVersionProvider.notifier).state++;
                  setState(() {});
                }
              },
            ),
          ),
          SettingsTile(
            icon: Icons.auto_awesome_rounded,
            iconColor: AppColors.softLavender,
            title: 'Spawn in Order',
            subtitle: settings.starrySkyInOrder
                ? 'Cycles through shapes cleanly in order'
                : 'Random glowing shapes & colors',
            trailing: Switch(
              value: settings.starrySkyInOrder,
              activeThumbColor: AppColors.softLavender,
              onChanged: (val) async {
                await settings.setStarrySkyInOrder(val);
                ref.read(starrySkySettingsVersionProvider.notifier).state++;
                setState(() {});
              },
            ),
          ),

          const SectionHeader(label: 'Difficulty & Calmness'),
          SettingsTile(
            icon: Icons.star_rounded,
            iconColor: AppColors.softSky,
            title: 'Max Shapes on Sky',
            subtitle: 'Adjust how many shapes float at once',
            trailing: DropdownButton<int>(
              value: const [3, 5, 8].contains(settings.starrySkyMaxShapes)
                  ? settings.starrySkyMaxShapes
                  : 5,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: 3, child: Text('3 Shapes (Calm)')),
                DropdownMenuItem(value: 5, child: Text('5 Shapes (Normal)')),
                DropdownMenuItem(value: 8, child: Text('8 Shapes (Lively)')),
              ],
              onChanged: (val) async {
                if (val != null) {
                  await settings.setStarrySkyMaxShapes(val);
                  ref.read(starrySkySettingsVersionProvider.notifier).state++;
                  setState(() {});
                }
              },
            ),
          ),

          const SubSectionHeader(label: 'Shape Drift Speed'),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Slower',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      'Faster',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _speed,
                  min: 0.5,
                  max: 1.5,
                  divisions: 2,
                  activeColor: AppColors.softLavender,
                  label: _speed == 0.5
                      ? 'Slow'
                      : (_speed == 1.0 ? 'Normal' : 'Fast'),
                  onChanged: (val) => setState(() => _speed = val),
                  onChangeEnd: (val) async {
                    await settings.setStarrySkySpeed(val);
                    ref.read(starrySkySettingsVersionProvider.notifier).state++;
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 60),
        ],
      ),
    );
  }
}
