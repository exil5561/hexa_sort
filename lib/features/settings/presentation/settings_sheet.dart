import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/bloom_theme.dart';
import '../../../core/ads/ad_mob_privacy_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/bloom_button.dart';
import '../../../shared/widgets/bloom_ui.dart';
import '../../intro/intro_screen.dart';
import '../../progression/application/progress_controller.dart';
import '../application/settings_controller.dart';
import 'about_sheet.dart';

Future<void> showSettingsSheet(
  BuildContext context, {
  bool showAbout = false,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  builder: (_) => SettingsSheet(showAbout: showAbout),
);

final _privacyPolicy = Uri.parse('https://taslaktech.com/hexa_bloom/privacy/');

Future<void> _openPrivacyPolicy(BuildContext context) async {
  try {
    if (await launchUrl(_privacyPolicy, mode: LaunchMode.externalApplication)) {
      return;
    }
  } on Exception {
    // Keep the address available when the device cannot open a browser.
  }
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.privacyPolicy),
      content: SelectableText(
        _privacyPolicy.toString(),
        textDirection: TextDirection.ltr,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).closeButtonLabel),
        ),
      ],
    ),
  );
}

class SettingsSheet extends ConsumerWidget {
  const SettingsSheet({super.key, this.showAbout = false});

  // Only the home menu offers the portfolio, never the pause menu.
  final bool showAbout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: BloomCard(
          padding: EdgeInsets.zero,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * .86,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.settings,
                          maxLines: 2,
                          overflow: TextOverflow.fade,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      BloomIconButton(
                        icon: Icons.close_rounded,
                        tooltip: l10n.closeSettings,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  _Toggle(
                    icon: Icons.music_note_rounded,
                    label: l10n.music,
                    value: settings.musicEnabled,
                    onChanged: controller.setMusic,
                  ),
                  _Toggle(
                    icon: Icons.volume_up_rounded,
                    label: l10n.soundEffects,
                    value: settings.sfxEnabled,
                    onChanged: controller.setSfx,
                  ),
                  _Toggle(
                    icon: Icons.vibration_rounded,
                    label: l10n.vibration,
                    value: settings.vibrationEnabled,
                    onChanged: controller.setVibration,
                  ),
                  _Toggle(
                    icon: Icons.motion_photos_off_rounded,
                    label: l10n.reducedMotion,
                    value: settings.reducedMotion,
                    onChanged: controller.setReducedMotion,
                  ),
                  _Toggle(
                    icon: Icons.contrast_rounded,
                    label: l10n.highContrast,
                    value: settings.highContrast,
                    onChanged: controller.setHighContrast,
                  ),
                  _LanguageTile(
                    label: l10n.language,
                    value: BloomLocales.nativeName(
                      settings.localeTag,
                      l10n.systemLanguage,
                    ),
                    onTap: () => _showLanguagePicker(
                      context,
                      currentTag: settings.localeTag,
                      onSelected: controller.setLocaleTag,
                    ),
                  ),
                  _SettingsAction(
                    icon: Icons.movie_rounded,
                    label: l10n.watchIntro,
                    onTap: () => replayIntro(context, ref),
                  ),
                  _SettingsAction(
                    icon: Icons.policy_outlined,
                    label: l10n.privacyPolicy,
                    onTap: () => _openPrivacyPolicy(context),
                  ),
                  FutureBuilder<bool>(
                    future: ref
                        .read(adMobPrivacyServiceProvider)
                        .isPrivacyOptionsRequired(),
                    builder: (context, snapshot) {
                      if (snapshot.data != true) {
                        return const SizedBox.shrink();
                      }
                      return _SettingsAction(
                        icon: Icons.privacy_tip_outlined,
                        label: l10n.privacyChoices,
                        onTap: () => ref
                            .read(adMobPrivacyServiceProvider)
                            .showPrivacyOptions(),
                      );
                    },
                  ),
                  if (showAbout)
                    _SettingsAction(
                      icon: Icons.info_outline_rounded,
                      label: l10n.aboutUs,
                      onTap: () => showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        useSafeArea: true,
                        builder: (_) => const AboutSheet(),
                      ),
                    ),
                  if (kDebugMode) ...[
                    const Divider(height: 28),
                    ListTile(
                      minTileHeight: 56,
                      contentPadding: EdgeInsets.zero,
                      onTap: () async {
                        await ref.read(progressProvider.notifier).reset();
                        if (context.mounted) Navigator.pop(context);
                      },
                      leading: const Icon(Icons.restart_alt_rounded),
                      title: Text(
                        l10n.developerResetProgress,
                        maxLines: 2,
                        overflow: TextOverflow.fade,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsAction extends StatelessWidget {
  const _SettingsAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 10),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .72),
      borderRadius: BorderRadius.circular(18),
    ),
    child: ListTile(
      minTileHeight: 64,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      leading: Icon(icon, color: BloomColors.deepMint),
      title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    ),
  );
}

Future<void> _showLanguagePicker(
  BuildContext context, {
  required String currentTag,
  required ValueChanged<String> onSelected,
}) async {
  final selected = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      final l10n = context.l10n;
      final entries = <(String, String)>[
        (BloomLocales.systemTag, l10n.systemLanguage),
        for (final option in BloomLocales.options)
          (option.tag, option.nativeName),
      ];
      return FractionallySizedBox(
        heightFactor: .86,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            color: BloomColors.cream,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 10, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.chooseLanguage,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.closeSettings,
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 4),
                  itemBuilder: (context, index) {
                    final (tag, name) = entries[index];
                    final selected = tag == currentTag;
                    return Semantics(
                      selected: selected,
                      button: true,
                      child: ListTile(
                        minTileHeight: 54,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        tileColor: selected
                            ? BloomColors.mint.withValues(alpha: .24)
                            : Colors.white.withValues(alpha: .62),
                        leading: Icon(
                          selected
                              ? Icons.check_circle_rounded
                              : Icons.language_rounded,
                          color: selected
                              ? BloomColors.deepMint
                              : BloomColors.ink,
                        ),
                        title: Text(
                          name,
                          textDirection: tag == 'ar'
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        onTap: () => Navigator.pop(context, tag),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
  if (selected != null) onSelected(selected);
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$label, $value',
    child: Container(
      margin: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        minTileHeight: 64,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        leading: const Icon(
          Icons.language_rounded,
          color: BloomColors.deepMint,
        ),
        title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
        subtitle: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    ),
  );
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    child: Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(18),
      ),
      child: SwitchListTile.adaptive(
        contentPadding: EdgeInsets.zero,
        secondary: Icon(icon, color: BloomColors.deepMint),
        title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
        value: value,
        activeTrackColor: BloomColors.mint,
        onChanged: onChanged,
      ),
    ),
  );
}
