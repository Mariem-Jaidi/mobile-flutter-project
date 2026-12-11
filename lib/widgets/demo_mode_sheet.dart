import 'package:flutter/material.dart';

import '../services/festive_controller.dart';
import '../theme/aura_theme.dart';

/// Panneau de démonstration réservé à la présentation / au développement.
/// Permet de tester toutes les fonctionnalités festives sans attendre décembre.
class DemoModeSheet extends StatelessWidget {
  final FestiveController controller;
  final VoidCallback onReplayIntro;

  const DemoModeSheet({
    super.key,
    required this.controller,
    required this.onReplayIntro,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final simDay =
            controller.simulatedDecemberDay ??
            controller.currentDate.day.clamp(1, 24);

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AuraColors.softBorder,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AuraColors.deepBurgundy.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.tune_rounded,
                        color: AuraColors.deepBurgundy,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mode Démonstration',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AuraColors.deepEspresso,
                            ),
                          ),
                          Text(
                            'Réservé à la présentation · Stockage local uniquement',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AuraColors.mutedText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Activer le mode démo
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AuraColors.deepBurgundy,
                  title: const Text(
                    'Activer le mode démonstration',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  ),
                  subtitle: const Text(
                    'Permet de simuler la saison de Noël et les dates du calendrier.',
                    style: TextStyle(fontSize: 12),
                  ),
                  value: controller.isDemoMode,
                  onChanged: (v) => controller.setDemoMode(v),
                ),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AuraColors.pineGreen,
                  title: const Text(
                    'Forcer le thème Christmas Edition',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: const Text(
                    'Affiche la boutique de Noël quelle que soit la date.',
                    style: TextStyle(fontSize: 12),
                  ),
                  value: controller.forceChristmasSeason,
                  onChanged: (v) => controller.setForceChristmasSeason(v),
                ),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeThumbColor: AuraColors.champagneGold,
                  title: const Text(
                    'Musique de Noël activée',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  value: controller.isSoundEnabled,
                  onChanged: (v) => controller.setSoundEnabled(v),
                ),

                const Divider(height: 24),

                // Simulation du jour de décembre pour le calendrier de l'Avent
                Text(
                  'Jour simulé (Calendrier de l\'Avent) : $simDay décembre',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                    color: AuraColors.deepEspresso,
                  ),
                ),
                Slider(
                  value: simDay.toDouble(),
                  min: 1,
                  max: 24,
                  divisions: 23,
                  activeColor: AuraColors.deepBurgundy,
                  label: '$simDay déc.',
                  onChanged: (val) =>
                      controller.setSimulatedDecemberDay(val.round()),
                ),

                const SizedBox(height: 8),

                // Actions rapides de test
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _actionChip(
                      icon: Icons.play_circle_outline_rounded,
                      label: 'Relancer l\'intro Noël',
                      onTap: () {
                        Navigator.pop(context);
                        onReplayIntro();
                      },
                    ),
                    _actionChip(
                      icon: Icons.refresh_rounded,
                      label: 'Réinitialiser Spin & Win',
                      onTap: () async {
                        await controller.resetSpinForDemo();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Spin & Win réinitialisé : vous pouvez rejouer !',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                    _actionChip(
                      icon: Icons.calendar_today_rounded,
                      label: 'Vider le calendrier',
                      onTap: () async {
                        await controller.resetAdventCalendarForDemo();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Cases du calendrier réinitialisées.',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                    _actionChip(
                      icon: Icons.local_offer_outlined,
                      label: 'Créer code promo AURA15',
                      onTap: () async {
                        await controller.addSampleDemoReward();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Code promo AURA15 (-15 %) ajouté à Mes récompenses !',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                    _actionChip(
                      icon: Icons.restart_alt_rounded,
                      label: 'Réinitialiser intro auto',
                      onTap: () async {
                        await controller.resetIntroSeenForDemo();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'L\'intro se relancera au prochain démarrage.',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _actionChip({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ActionChip(
      avatar: Icon(icon, size: 17, color: AuraColors.deepBurgundy),
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: AuraColors.deepEspresso,
        ),
      ),
      backgroundColor: AuraColors.creamBeige,
      side: const BorderSide(color: AuraColors.softBorder),
      onPressed: onTap,
    );
  }
}
