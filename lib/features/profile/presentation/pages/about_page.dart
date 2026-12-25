import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:benin_tour/core/config/app_constants.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/core/widgets/pressable_scale.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  Future<void> _launchExternal(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(title: const Text('À propos')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: <Widget>[
          Text(
            'Benin Tour',
            style: AppTheme.headline(context, fontSize: 28),
          ),
          const SizedBox(height: 4),
          Text(
            'Version ${AppConstants.appVersion}',
            style: AppTheme.tabular(
              context,
              fontSize: 13,
              color: palette.inkTertiary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Un guide mobile indépendant conçu pour explorer les 101 sites culturels, historiques et naturels répartis dans les 12 départements du Bénin, accessible même hors-ligne.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 28),
          Text(
            'Contributeurs & sources',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Divider(color: palette.hairline, height: 1),
          _CreditRow(
            name: 'Juvenal le Guide',
            role: 'Guide touristique & contributeur principal',
            linkLabel: '@juvenal_le_guide',
            onTap: () =>
                _launchExternal('https://www.tiktok.com/@juvenal_le_guide'),
          ),
          Divider(color: palette.hairline, height: 1),
          const _CreditRow(
            name: 'Elie Hounsou',
            role: 'Contributeur de contenus touristiques et culturels',
          ),
          Divider(color: palette.hairline, height: 1),
          const _CreditRow(
            name: 'Shariyat Ganse',
            role: 'Conception, architecture & développement',
          ),
          Divider(color: palette.hairline, height: 1),
          const _CreditRow(
            name: 'Wikimedia Commons & OpenStreetMap',
            role: 'Photographies sous licences libres CC & données cartographiques',
          ),
          Divider(color: palette.hairline, height: 1),
          const SizedBox(height: 26),
          PressableScale(
            onTap: () => _launchExternal('mailto:${AppConstants.contactEmail}'),
            child: Container(
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: palette.canvasSubtle,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'Écrire à ${AppConstants.contactEmail}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreditRow extends StatelessWidget {
  const _CreditRow({
    required this.name,
    required this.role,
    this.linkLabel,
    this.onTap,
  });

  final String name;
  final String role;
  final String? linkLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(role, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (linkLabel != null && onTap != null)
            PressableScale(
              onTap: onTap,
              child: Text(
                linkLabel!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
