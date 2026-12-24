import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:benin_tour/core/config/app_constants.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';
import 'package:benin_tour/core/widgets/benin_pattern_painter.dart';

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
        padding: const EdgeInsets.all(22),
        children: <Widget>[
          Text(
            'BENIN TOUR • VERSION ${AppConstants.appVersion}',
            style: AppTheme.monoMeta(context, color: palette.terracotta),
          ),
          const SizedBox(height: 6),
          Text(
            'Célébrer le patrimoine vivant du Bénin',
            style: AppTheme.editorialSerif(context, fontSize: 28),
          ),
          const SizedBox(height: 14),
          Text(
            'Benin Tour est une application Android indépendante dédiée à la découverte des 101 sites emblématiques répartis dans les 12 départements du Bénin : palais royaux, musées, sites UNESCO, forêts sacrées, cascades, parcs nationaux et plages.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 22),
          const BeninEditorialDivider(),
          const SizedBox(height: 20),
          Text('CRÉDITS & CONTRIBUTEURS', style: AppTheme.monoMeta(context)),
          const SizedBox(height: 12),
          _CreditCard(
            name: 'Juvenal le Guide',
            role: 'Guide touristique & contributeur principal de contenus',
            linkLabel: 'TikTok : @juvenal_le_guide',
            onTapLink: () => _launchExternal(
              'https://www.tiktok.com/@juvenal_le_guide',
            ),
          ),
          const _CreditCard(
            name: 'Elie Hounsou',
            role: 'Contributeur de contenus touristiques et culturels',
          ),
          const _CreditCard(
            name: 'Shariyat Ganse',
            role: 'Conception, architecture & développement',
          ),
          const _CreditCard(
            name: 'Communauté Wikimedia Commons & OpenStreetMap',
            role: 'Photographies sous licences libres CC & données cartographiques',
          ),
          const SizedBox(height: 20),
          Text('CONTACT', style: AppTheme.monoMeta(context)),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () =>
                _launchExternal('mailto:${AppConstants.contactEmail}'),
            icon: const Icon(Icons.mail_outline_rounded, size: 18),
            label: const Text(AppConstants.contactEmail),
          ),
        ],
      ),
    );
  }
}

class _CreditCard extends StatelessWidget {
  const _CreditCard({
    required this.name,
    required this.role,
    this.linkLabel,
    this.onTapLink,
  });

  final String name;
  final String role;
  final String? linkLabel;
  final VoidCallback? onTapLink;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(name, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(role, style: Theme.of(context).textTheme.bodySmall),
          if (linkLabel != null && onTapLink != null) ...<Widget>[
            const SizedBox(height: 6),
            GestureDetector(
              onTap: onTapLink,
              child: Text(
                linkLabel!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: palette.terracotta,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
