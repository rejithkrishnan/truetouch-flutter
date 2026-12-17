import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../baby_piano/models/piano_mode.dart';
import '../../baby_piano/providers/baby_piano_provider.dart';
import '../widgets/settings_shared_widgets.dart';

class BabyPianoSettingsScreen extends ConsumerStatefulWidget {
  const BabyPianoSettingsScreen({super.key});

  @override
  ConsumerState<BabyPianoSettingsScreen> createState() =>
      _BabyPianoSettingsScreenState();
}

class _BabyPianoSettingsScreenState
    extends ConsumerState<BabyPianoSettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsServiceProvider);
    final currentDefaultMode =
        PianoInstrumentMode.fromKey(settings.babyPianoDefaultMode);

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
          'Baby Piano Settings',
          style: TextStyle(
            color: AppColors.titleText,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SectionHeader(label: 'Musical Scale & Labels'),
          SettingsTile(
            icon: Icons.music_note_rounded,
            iconColor: AppColors.goldenSunbeam,
            title: 'Pentatonic Scale',
            subtitle: settings.babyPianoPentatonic
                ? 'Harmonious toddler scale (C-D-E-G-A-C-D-E)'
                : 'Full C-Major scale (C4 to C5)',
            trailing: Switch(
              value: settings.babyPianoPentatonic,
              activeThumbColor: AppColors.goldenSunbeam,
              onChanged: (val) async {
                await settings.setBabyPianoPentatonic(val);
                ref.read(babyPianoSettingsVersionProvider.notifier).state++;
                setState(() {});
              },
            ),
          ),
          SettingsTile(
            icon: Icons.label_rounded,
            iconColor: AppColors.softSky,
            title: 'Show Note Labels',
            subtitle: settings.babyPianoShowLabels
                ? 'Displays note names (C4, D4...) on keys'
                : 'Clean color-only keys for toddlers',
            trailing: Switch(
              value: settings.babyPianoShowLabels,
              activeThumbColor: AppColors.softSky,
              onChanged: (val) async {
                await settings.setBabyPianoShowLabels(val);
                ref.read(babyPianoSettingsVersionProvider.notifier).state++;
                setState(() {});
              },
            ),
          ),
          const SectionHeader(label: 'Animal Orchestra & Mode'),
          SettingsTile(
            icon: Icons.record_voice_over_rounded,
            iconColor: AppColors.softMint,
            title: 'Speak Animal Names',
            subtitle: settings.babyPianoSpeakAnimals
                ? 'Says animal name before playing its sound'
                : 'Plays animal sound immediately on tap',
            trailing: Switch(
              value: settings.babyPianoSpeakAnimals,
              activeThumbColor: AppColors.softMint,
              onChanged: (val) async {
                await settings.setBabyPianoSpeakAnimals(val);
                ref.read(babyPianoSettingsVersionProvider.notifier).state++;
                setState(() {});
              },
            ),
          ),
          SettingsTile(
            icon: Icons.piano_rounded,
            iconColor: AppColors.softLavender,
            title: 'Default Instrument Mode',
            subtitle: 'Instrument shown when opening Baby Piano',
            trailing: DropdownButton<String>(
              value: currentDefaultMode.key,
              underline: const SizedBox.shrink(),
              items: PianoInstrumentMode.values.map((mode) {
                return DropdownMenuItem<String>(
                  value: mode.key,
                  child: Text('${mode.emoji} ${mode.label}'),
                );
              }).toList(),
              onChanged: (val) async {
                if (val != null) {
                  await settings.setBabyPianoDefaultMode(val);
                  ref.read(babyPianoSettingsVersionProvider.notifier).state++;
                  setState(() {});
                }
              },
            ),
          ),
          const SizedBox(height: 60),
        ],
      ),
    );
  }
}
