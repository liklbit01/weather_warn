import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';

class ReferencesPage extends StatelessWidget {
  const ReferencesPage({super.key});

  Future<void> _openUrl(BuildContext context, String url) async {
    try {
      final opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );

      if (opened) return;
    } catch (_) {
      // 顯示下方的錯誤提示。
    }

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.openLinkError,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.referencesTitle),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _ReferenceCard(
              icon: Icons.cloud_outlined,
              title: '日本気象協会',
              description: 'tenki.jp',
              websiteLabel: l10n.officialWebsite,
              onWebsite: () => _openUrl(
                context,
                'https://tenki.jp/',
              ),
              appLabel: l10n.appInformation,
              onApp: () => _openUrl(
                context,
                'https://tenki.jp/pr/app-lp.html',
              ),
            ),
            const SizedBox(height: 16),
            _ReferenceCard(
              icon: Icons.cloud_outlined,
              title: '交通部中央氣象署',
              description: l10n.cwaDescription,
              websiteLabel: l10n.officialWebsite,
              onWebsite: () => _openUrl(
                context,
                'https://www.cwa.gov.tw/V8/C/',
              ),
              appLabel: l10n.appInformation,
              onApp: () => _openUrl(
                context,
                'https://www.cwa.gov.tw/V8/C/S/eservice/app/app_w.html',
              ),
            ),
            const SizedBox(height: 16),
            _ReferenceCard(
              icon: Icons.work_outline,
              title: '行政院人事行政總處',
              description: l10n.dgpaDescription,
              websiteLabel: l10n.closureInformation,
              onWebsite: () => _openUrl(
                context,
                'https://www.dgpa.gov.tw/typh/daily/nds.html',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReferenceCard extends StatelessWidget {
  const _ReferenceCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.websiteLabel,
    required this.onWebsite,
    this.appLabel,
    this.onApp,
  });

  final IconData icon;
  final String title;
  final String description;
  final String websiteLabel;
  final VoidCallback onWebsite;
  final String? appLabel;
  final VoidCallback? onApp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  size: 32,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: onWebsite,
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: Text(websiteLabel),
                ),
                if (onApp != null && appLabel != null)
                  OutlinedButton.icon(
                    onPressed: onApp,
                    icon: const Icon(Icons.smartphone, size: 18),
                    label: Text(appLabel!),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}