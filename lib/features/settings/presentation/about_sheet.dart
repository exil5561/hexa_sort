import 'package:flutter/material.dart';

import '../../../app/theme/bloom_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/bloom_button.dart';
import '../../../shared/widgets/bloom_ui.dart';

class AboutSheet extends StatelessWidget {
  const AboutSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context).textTheme;
    final products = [
      ('liquid-sort-puzzle', 'Liquid Sort Puzzle', l10n.liquidSortDescription),
      ('esimstep', 'eSIMstep', l10n.esimstepDescription),
      ('vonuq', 'Vonuq', l10n.vonuqDescription),
      ('icbc', 'ICBC Practice Test', l10n.icbcDescription),
      ('sendfastmail', 'SendFastMail', l10n.sendFastMailDescription),
    ];
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: BloomCard(
          padding: EdgeInsets.zero,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(17, 18, 17, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const _Logo('hexa-bloom', size: 56),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.aboutUs,
                              style: theme.headlineMedium?.copyWith(
                                fontSize: 24,
                              ),
                            ),
                          ),
                          Text(
                            'TaslakTech',
                            style: theme.bodyLarge?.copyWith(
                              color: const Color(0xff087359),
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    BloomIconButton(
                      icon: Icons.close_rounded,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Text(
                  l10n.aboutStudio,
                  style: theme.bodyMedium?.copyWith(
                    color: BloomColors.ink,
                    height: 1.45,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 18),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.otherProducts,
                    style: theme.titleLarge?.copyWith(fontSize: 18),
                  ),
                ),
                for (final (id, name, description) in products)
                  MergeSemantics(
                    child: Container(
                      margin: const EdgeInsets.only(top: 9),
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .84),
                        borderRadius: BorderRadius.circular(19),
                      ),
                      child: Row(
                        children: [
                          _Logo(id, size: 46),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: theme.titleLarge?.copyWith(
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  description,
                                  style: theme.bodySmall?.copyWith(
                                    color: const Color(0xff535c77),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo(this.id, {required this.size});

  final String id;
  final double size;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      'assets/images/about/$id.webp',
      excludeFromSemantics: true,
      filterQuality: FilterQuality.high,
    );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * .24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1827305F),
            blurRadius: 7,
            offset: Offset(0, 2),
          ),
        ],
      ),
      // The supplied SendFastMail wordmark has its symbol in the left 30%.
      child: id == 'sendfastmail'
          ? FittedBox(
              child: ClipRect(
                child: Align(
                  alignment: Alignment.centerLeft,
                  widthFactor: .3,
                  child: image,
                ),
              ),
            )
          : image,
    );
  }
}
