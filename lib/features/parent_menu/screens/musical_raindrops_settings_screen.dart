import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../musical_raindrops/providers/musical_raindrops_provider.dart';
import '../widgets/settings_shared_widgets.dart';

class MusicalRaindropsSettingsScreen extends ConsumerStatefulWidget {
  const MusicalRaindropsSettingsScreen({super.key});

  @override
  ConsumerState<MusicalRaindropsSettingsScreen> createState() =>
      _MusicalRaindropsSettingsScreenState();
}

class _MusicalRaindropsSettingsScreenState
    extends ConsumerState<MusicalRaindropsSettingsScreen> {
  late double _speed;

  @override
  void initState() {
    super.initState();
    _speed = ref.read(settingsServiceProvider).raindropsSpeed;
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsServiceProvider);
    final voiceMode = const ['music', 'color', 'count']
            .contains(settings.raindropsVoiceMode)
        ? settings.raindropsVoiceMode
        : 'music';
    final maxDrops = const [4, 6, 8].contains(settings.raindropsMaxDrops)
        ? settings.raindropsMaxDrops
        : 6;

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
          'Musical Raindrops Settings',
          style: TextStyle(
            color: AppColors.titleText,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SectionHeader(label: 'Voice & Soundscape'),
          SettingsTile(
            icon: Icons.record_voice_over_rounded,
            iconColor: AppColors.softLavender,
            title: 'Voice Feedback Mode',
            subtitle: switch (voiceMode) {
              'color' => 'Speaks the raindrop color on tap',
              'count' => 'Counts tapped raindrops from 1 to 10',
              _ => 'Pure pentatonic music notes only',
            },
            trailing: DropdownButton<String>(
              value: voiceMode,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: 'music', child: Text('Music Only')),
                DropdownMenuItem(value: 'color', child: Text('Speak Color')),
                DropdownMenuItem(value: 'count', child: Text('Count (1–10)')),
              ],
              onChanged: (val) async {
                if (val != null) {
                  await settings.setRaindropsVoiceMode(val);
                  ref
                      .read(musicalRaindropsSettingsVersionProvider.notifier)
                      .state++;
                  setState(() {});
                }
              },
            ),
          ),
          SettingsTile(
            icon: Icons.water_drop_rounded,
            iconColor: AppColors.softSky,
            title: 'Ambient Rain Sound',
            subtitle: settings.raindropsAmbientRain
                ? 'Gentle background rain ambience enabled'
                : 'Background rain ambience muted',
            trailing: Switch(
              value: settings.raindropsAmbientRain,
              activeThumbColor: AppColors.softSky,
              onChanged: (val) async {
                await settings.setRaindropsAmbientRain(val);
                ref
                    .read(musicalRaindropsSettingsVersionProvider.notifier)
                    .state++;
                setState(() {});
              },
            ),
          ),
          const SectionHeader(label: 'Raindrop Physics'),
          SettingsTile(
            icon: Icons.grain_rounded,
            iconColor: AppColors.softMint,
            title: 'Raindrop Density',
            subtitle: 'Adjust how many raindrops fall at once',
            trailing: DropdownButton<int>(
              value: maxDrops,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: 4, child: Text('4 Drops (Calm)')),
                DropdownMenuItem(value: 6, child: Text('6 Drops (Normal)')),
                DropdownMenuItem(value: 8, child: Text('8 Drops (Lively)')),
              ],
              onChanged: (val) async {
                if (val != null) {
                  await settings.setRaindropsMaxDrops(val);
                  ref
                      .read(musicalRaindropsSettingsVersionProvider.notifier)
                      .state++;
                  setState(() {});
                }
              },
            ),
          ),
          const SubSectionHeader(label: 'Fall Speed'),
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
                  activeColor: AppColors.softSky,
                  label: _speed == 0.5
                      ? 'Slow'
                      : (_speed == 1.0 ? 'Normal' : 'Fast'),
                  onChanged: (val) => setState(() => _speed = val),
                  onChangeEnd: (val) async {
                    await settings.setRaindropsSpeed(val);
                    ref
                        .read(musicalRaindropsSettingsVersionProvider.notifier)
                        .state++;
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
