import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/services/storage_service.dart';
import 'package:blockmagic/core/utils/haptics_utils.dart';
import 'package:blockmagic/core/widgets/toon_kit.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final storage = Provider.of<StorageService>(context);

    return Scaffold(
      body: ToonBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Column(
              children: [
                const ToonHeader(title: 'SETTINGS'),
                const SizedBox(height: 20),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      PopIn(
                        delay: const Duration(milliseconds: 100),
                        from: const Offset(-40, 0),
                        child: _tile(
                          asset: AppAssets.btnSound,
                          icon: Icons.volume_up_rounded,
                          color: Toon.blue,
                          title: 'Sound Effects',
                          subtitle: 'Enable gameplay sound effects',
                          value: storage.getSoundEnabled(),
                          onChanged: (val) async {
                            await storage.setSoundEnabled(val);
                            setState(() {});
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      PopIn(
                        delay: const Duration(milliseconds: 220),
                        from: const Offset(40, 0),
                        child: _tile(
                          asset: AppAssets.btnMusic,
                          icon: Icons.music_note_rounded,
                          color: Toon.purple,
                          title: 'Background Music',
                          subtitle: 'Enable immersive game audio',
                          value: storage.getMusicEnabled(),
                          onChanged: (val) async {
                            await storage.setMusicEnabled(val);
                            setState(() {});
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      PopIn(
                        delay: const Duration(milliseconds: 340),
                        from: const Offset(-40, 0),
                        child: _tile(
                          asset: AppAssets.magicWand,
                          icon: Icons.vibration_rounded,
                          color: Toon.pink,
                          title: 'Vibration & Haptics',
                          subtitle: 'Tactile feedback on placement',
                          value: storage.getVibrationEnabled(),
                          onChanged: (val) async {
                            await storage.setVibrationEnabled(val);
                            HapticsUtils.enabled = val;
                            setState(() {});
                          },
                        ),
                      ),
                      const SizedBox(height: 22),
                      PopIn(
                        delay: const Duration(milliseconds: 480),
                        from: const Offset(0, 40),
                        child: ToonPanel(
                          padding: const EdgeInsets.all(16),
                          radius: 22,
                          borderColor: Toon.red.withValues(alpha: .7),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  ToonMedallion(color: Toon.red, icon: Icons.warning_amber_rounded, asset: AppAssets.btnRestart, size: 42),
                                  const SizedBox(width: 12),
                                  const StrokeText('DANGER ZONE', size: 17, stroke: Toon.redDark, strokeWidth: 5, align: TextAlign.left, letterSpacing: 1),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text('Reset scores, stats, and progress. This cannot be undone.',
                                  style: TextStyle(color: Toon.ink.withValues(alpha: .66), fontSize: 13, height: 1.4)),
                              const SizedBox(height: 16),
                              ToonButton(
                                label: 'RESET ALL PROGRESS',
                                icon: Icons.delete_forever_rounded,
                                colors: const [Color(0xFFFF7A9C), Color(0xFFD72660)],
                                height: 50,
                                fontSize: 16,
                                onTap: () => _confirmReset(context, storage),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tile({
    required String asset,
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ToonPanel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      radius: 22,
      borderColor: value ? color.withValues(alpha: .8) : Toon.creamBorder.withValues(alpha: .3),
      child: Row(
        children: [
          ToonMedallion(color: value ? color : const Color(0xFF5560A8), icon: icon, asset: asset, size: 50),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Toon.ink, fontSize: 16, fontWeight: FontWeight.w900)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(color: Toon.ink.withValues(alpha: .6), fontSize: 12)),
              ],
            ),
          ),
          ToonSwitch(value: value, onChanged: onChanged, color: color),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context, StorageService storage) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: ToonPanel(
          padding: const EdgeInsets.all(20),
          radius: 26,
          borderColor: Toon.red.withValues(alpha: .8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ToonMedallion(color: Toon.red, icon: Icons.warning_rounded, asset: AppAssets.btnRestart, size: 72),
              const SizedBox(height: 14),
              const StrokeText('RESET PROGRESS', size: 22, stroke: Toon.red, strokeWidth: 5),
              const SizedBox(height: 8),
              Text('Are you sure you want to reset all scores and statistics?',
                  textAlign: TextAlign.center, style: TextStyle(color: Toon.ink.withValues(alpha: .75), height: 1.4)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ToonButton(
                      label: 'CANCEL',
                      colors: const [Color(0xFF7AA8FF), Color(0xFF4A3BD8)],
                      height: 50,
                      fontSize: 16,
                      onTap: () => Navigator.pop(ctx),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ToonButton(
                      label: 'RESET',
                      colors: const [Color(0xFFFF7A9C), Color(0xFFD72660)],
                      height: 50,
                      fontSize: 16,
                      onTap: () async {
                        await storage.resetProgress();
                        HapticsUtils.enabled = storage.getVibrationEnabled();
                        if (!context.mounted) return;
                        Navigator.pop(ctx);
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: Toon.cream,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Toon.outline, width: 3)),
                            content: const Text('Progress reset successfully!', style: TextStyle(color: Toon.ink, fontWeight: FontWeight.w700)),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}