import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:blockmagic/core/constants/assets.dart';
import 'package:blockmagic/core/constants/colors.dart';
import 'package:blockmagic/core/services/storage_service.dart';
import 'package:blockmagic/core/utils/haptics_utils.dart';
import 'package:blockmagic/core/widgets/asset_icon_button.dart';
import 'package:blockmagic/core/widgets/game_background.dart';
import 'package:blockmagic/core/widgets/neon_panel.dart';
import 'package:blockmagic/core/widgets/primary_button.dart';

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
      body: GameBackground(
        imagePath: AppAssets.bg,
        imageOpacity: 0.22,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Column(
              children: [
                Row(
                  children: [
                    AssetIconButton(
                      assetPath: AppAssets.btnBack,
                      fallbackIcon: Icons.arrow_back_ios_new_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'SETTINGS',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900, letterSpacing: 1.1),
                      ),
                    ),
                    const SizedBox(width: 44),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      _buildSwitchTile(
                        asset: AppAssets.btnSound,
                        title: 'Sound Effects',
                        subtitle: 'Enable gameplay sound effects',
                        value: storage.getSoundEnabled(),
                        onChanged: (val) async {
                          await storage.setSoundEnabled(val);
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildSwitchTile(
                        asset: AppAssets.btnMusic,
                        title: 'Background Music',
                        subtitle: 'Enable immersive game audio',
                        value: storage.getMusicEnabled(),
                        onChanged: (val) async {
                          await storage.setMusicEnabled(val);
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildSwitchTile(
                        asset: AppAssets.magicWand,
                        title: 'Vibration & Haptics',
                        subtitle: 'Tactile feedback on placement',
                        value: storage.getVibrationEnabled(),
                        onChanged: (val) async {
                          await storage.setVibrationEnabled(val);
                          HapticsUtils.enabled = val;
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: 20),
                      NeonPanel(
                        padding: const EdgeInsets.all(16),
                        borderRadius: 20,
                        borderColor: Colors.redAccent.withValues(alpha: 0.25),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Image.asset(AppAssets.btnRestart, width: 28, height: 28, fit: BoxFit.contain, errorBuilder: (_, _, _) => const Icon(Icons.refresh_rounded, color: Colors.redAccent)),
                                const SizedBox(width: 10),
                                const Text('Danger Zone', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text('Reset scores, stats, and progress. This cannot be undone.',
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.66), fontSize: 13, height: 1.4)),
                            const SizedBox(height: 14),
                            PrimaryGameButton(
                              label: 'Reset All Progress',
                              icon: Icons.delete_forever_rounded,
                              gradientColors: const [Color(0xFFFF5A5A), Color(0xFFC62828)],
                              onTap: () => _confirmReset(context, storage),
                            ),
                          ],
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

  Widget _buildSwitchTile({
    required String asset,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return NeonPanel(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      borderRadius: 20,
      borderColor: value ? AppColors.neonCyan.withValues(alpha: 0.28) : Colors.white.withValues(alpha: 0.08),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: AppColors.electricBlue.withValues(alpha: 0.12),
              border: Border.all(color: AppColors.electricBlue.withValues(alpha: 0.18)),
            ),
            child: Image.asset(asset, fit: BoxFit.contain, errorBuilder: (_, _, _) => const Icon(Icons.settings, color: Colors.white)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(color: Colors.white.withValues(alpha: 0.62), fontSize: 12)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: AppColors.neonCyan.withValues(alpha: 0.7),
            inactiveThumbColor: Colors.white70,
            inactiveTrackColor: Colors.white12,
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context, StorageService storage) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: NeonPanel(
          padding: const EdgeInsets.all(20),
          borderRadius: 24,
          borderColor: Colors.redAccent.withValues(alpha: 0.35),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(AppAssets.btnRestart, width: 52, height: 52, fit: BoxFit.contain, errorBuilder: (_, _, _) => const Icon(Icons.warning_rounded, color: Colors.redAccent, size: 52)),
              const SizedBox(height: 12),
              const Text('Reset Progress', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text('Are you sure you want to reset all scores and statistics?',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withValues(alpha: 0.72), height: 1.4)),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(child: PrimaryGameButton(label: 'Cancel', outlined: true, onTap: () => Navigator.pop(ctx), height: 48)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PrimaryGameButton(
                      label: 'Reset',
                      gradientColors: const [Color(0xFFFF5A5A), Color(0xFFC62828)],
                      height: 48,
                      onTap: () async {
                        await storage.resetProgress();
                        HapticsUtils.enabled = storage.getVibrationEnabled();
                        if (!context.mounted) return;
                        Navigator.pop(ctx);
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: AppColors.cardDark,
                            content: const Text('Progress reset successfully!', style: TextStyle(color: Colors.white)),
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
