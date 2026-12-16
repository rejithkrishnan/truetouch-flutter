import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import 'premium_animated_text.dart';

class ChildOnboardingDialog extends ConsumerStatefulWidget {
  const ChildOnboardingDialog({super.key});

  @override
  ConsumerState<ChildOnboardingDialog> createState() => _ChildOnboardingDialogState();
}

class _ChildOnboardingDialogState extends ConsumerState<ChildOnboardingDialog> {
  final TextEditingController _nicknameController = TextEditingController();
  int _selectedAge = 2; // Default to 2 years

  final List<_AgeOption> _ageOptions = const [
    _AgeOption(
      age: 1,
      title: '1 Year',
      subtitle: 'First words & basic objects',
      icon: Icons.child_care_rounded,
      color: AppColors.softCoral,
    ),
    _AgeOption(
      age: 2,
      title: '2 Years',
      subtitle: 'Everyday things & animals',
      icon: Icons.cruelty_free_rounded,
      color: AppColors.softMint,
    ),
    _AgeOption(
      age: 3,
      title: '3 Years',
      subtitle: 'Curious explorer & instruments',
      icon: Icons.explore_rounded,
      color: AppColors.softSky,
    ),
    _AgeOption(
      age: 4,
      title: '4 Years',
      subtitle: 'Pre-K discovery & nature',
      icon: Icons.auto_awesome_rounded,
      color: AppColors.softLavender,
    ),
    _AgeOption(
      age: 5,
      title: '5+ Years',
      subtitle: 'All content & full vocabulary',
      icon: Icons.school_rounded,
      color: AppColors.goldenSunbeam,
    ),
  ];

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }

  void _onSave() async {
    final settings = ref.read(settingsServiceProvider);
    if (settings.isVibrationEnabled) {
      HapticFeedback.heavyImpact();
    }

    final name = _nicknameController.text.trim();
    if (name.isNotEmpty) {
      await settings.setChildName(name);
    }
    await settings.setChildAge(_selectedAge);
    await settings.setHasCompletedOnboarding(true);

    ref.read(childAgeProvider.notifier).state = _selectedAge;

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsServiceProvider);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 680),
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Column(
            children: [
              // ── Header Banner ──
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFFFE8D6),
                      Color(0xFFFFF7ED),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border(
                    bottom: BorderSide(
                      color: Color(0xFFF1D7C0),
                      width: 1.5,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      '🧸',
                      style: TextStyle(fontSize: 38),
                    ),
                    const SizedBox(height: 6),
                    const PremiumAnimatedText(
                      text: 'Welcome to TrueTouch!',
                      style: TextStyle(
                        fontFamily: 'Quicksand',
                        fontSize: 22,
                        color: Color(0xFF2D3748),
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Personalize your child\'s learning journey',
                      style: TextStyle(
                        fontFamily: 'Quicksand',
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              // ── Scrollable Form Body ──
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  children: [
                    // Nickname field
                    Text(
                      'Child\'s Nickname (Optional)',
                      style: TextStyle(
                        fontFamily: 'Quicksand',
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _nicknameController,
                      style: const TextStyle(fontFamily: 'Quicksand', fontSize: 15),
                      decoration: InputDecoration(
                        hintText: 'e.g. Leo or Maya',
                        hintStyle: TextStyle(
                          fontFamily: 'Quicksand',
                          color: Colors.grey.shade400,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(
                            color: AppColors.softSky,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Age selector header
                    Row(
                      children: [
                        Text(
                          'How old is your child?',
                          style: TextStyle(
                            fontFamily: 'Quicksand',
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.softMint.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Age-Adaptive',
                            style: TextStyle(
                              fontFamily: 'Quicksand',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F766E),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Only age-appropriate cards and questions will be shown across all games.',
                      style: TextStyle(
                        fontFamily: 'Quicksand',
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Age Option Cards
                    ..._ageOptions.map((opt) {
                      final isSelected = _selectedAge == opt.age;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: InkWell(
                          onTap: () {
                            if (settings.isVibrationEnabled) {
                              HapticFeedback.selectionClick();
                            }
                            setState(() => _selectedAge = opt.age);
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? opt.color.withValues(alpha: 0.16)
                                  : const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected ? opt.color : Colors.grey.shade200,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: opt.color.withValues(alpha: 0.25),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(opt.icon, color: opt.color, size: 20),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        opt.title,
                                        style: TextStyle(
                                          fontFamily: 'Quicksand',
                                          fontSize: 15,
                                          fontWeight: isSelected
                                              ? FontWeight.w800
                                              : FontWeight.w700,
                                          color: isSelected
                                              ? Colors.black87
                                              : Colors.grey.shade800,
                                        ),
                                      ),
                                      Text(
                                        opt.subtitle,
                                        style: TextStyle(
                                          fontFamily: 'Quicksand',
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: opt.color,
                                    size: 22,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),

              // ── Bottom Action Button ──
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.goldenSunbeam,
                      foregroundColor: const Color(0xFF5A3A00),
                      elevation: 3,
                      shadowColor: AppColors.goldenSunbeam.withValues(alpha: 0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _onSave,
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Let\'s Play! ✨',
                          style: TextStyle(
                            fontFamily: 'Quicksand',
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AgeOption {
  final int age;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _AgeOption({
    required this.age,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}
