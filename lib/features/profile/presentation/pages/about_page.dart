import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('À propos de Benin Tour')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: ListView(
          children: <Widget>[
            Text(
              'Benin Tour',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Version 1.0.0',
              style: textTheme.bodySmall?.copyWith(color: Colors.black54),
            ),
            const SizedBox(height: 16),
            Text(
              'Benin Tour est une application mobile indépendante dédiée à la découverte des sites touristiques du Bénin : monuments, sites naturels, lieux spirituels, marchés et expériences immersives.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Text(
              'Crédits',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Les contenus de cette application ont été réalisés grâce aux contributions de passionnés du tourisme et de la culture béninoise.',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            const _CreditLine(
              name: 'Juvenal le Guide',
              role: 'Guide touristique et contributeur principal de contenus',
              extra: 'TikTok : @juvenal_le_guide',
              url:
                  'https://www.tiktok.com/@juvenal_le_guide?is_from_webapp=1&sender_device=pc',
            ),
            const _CreditLine(
              name: 'Elie Hounsou',
              role: 'Contributeur de contenus touristiques',
            ),
            const _CreditLine(
              name: 'Shariyat Ganse',
              role: 'Développement et conception de l’application',
            ),
            const SizedBox(height: 24),
            Text(
              'Contact',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Pour toute suggestion, question ou collaboration, vous pouvez écrire à :',
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () async {
                final uri = Uri(scheme: 'mailto', path: 'sewaganse@gmail.com');
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri);
                }
              },
              child: Text(
                'sewaganse@gmail.com',
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.teal,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreditLine extends StatelessWidget {
  const _CreditLine({
    required this.name,
    required this.role,
    this.extra,
    this.url,
  });

  final String name;
  final String role;
  final String? extra;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Icon(Icons.person_outline, size: 18, color: Colors.black54),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      name,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      role,
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (extra != null) ...<Widget>[
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const SizedBox(width: 26),
                Expanded(
                  child: GestureDetector(
                    onTap: url == null
                        ? null
                        : () async {
                            final uri = Uri.parse(url!);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(
                                uri,
                                mode: LaunchMode.externalApplication,
                              );
                            }
                          },
                    child: Text(
                      extra!,
                      style: textTheme.bodySmall?.copyWith(
                        color: Colors.teal,
                        decoration: url != null
                            ? TextDecoration.underline
                            : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
