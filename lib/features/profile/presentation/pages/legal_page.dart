import 'package:material_ui/material_ui.dart';

import 'package:benin_tour/core/config/app_constants.dart';
import 'package:benin_tour/core/theme/app_colors.dart';
import 'package:benin_tour/core/theme/app_theme.dart';

class LegalPage extends StatelessWidget {
  const LegalPage({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(title: const Text('Confidentialité & CGU')),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: <Widget>[
          Text(
            'DONNÉES PERSONNELLES',
            style: AppTheme.monoMeta(context, color: palette.terracotta),
          ),
          const SizedBox(height: 8),
          Text(
            'Benin Tour fonctionne pleinement sans création de compte (mode invité). Vos favoris, tampons du Passeport, score de quiz et notes personnelles sont stockés localement sur votre téléphone.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          Text(
            'Si vous choisissez de vous connecter avec Google, seuls votre identifiant Firebase, nom affiché, adresse e-mail, photo de profil et vos favoris/tampons sont synchronisés dans Cloud Firestore afin de les retrouver sur un autre appareil.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          Text(
            'LICENCES DES IMAGES & CARTES',
            style: AppTheme.monoMeta(context, color: palette.terracotta),
          ),
          const SizedBox(height: 8),
          Text(
            'Les fonds de carte proviennent des contributeurs OpenStreetMap et CARTO. Les photographies des sites sont issues de Wikimedia Commons sous licences libres (CC BY-SA / CC0) avec attribution indiquée sur chaque fiche.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 24),
          Text(
            'SUPPRESSION DE COMPTE & CONTACT',
            style: AppTheme.monoMeta(context, color: palette.terracotta),
          ),
          const SizedBox(height: 8),
          Text(
            'Pour toute demande de suppression de données ou signalement sur un site touristique, écrivez à ${AppConstants.contactEmail}.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
