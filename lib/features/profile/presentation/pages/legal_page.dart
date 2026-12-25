import 'package:material_ui/material_ui.dart';

import 'package:benin_tour/core/config/app_constants.dart';
import 'package:benin_tour/core/theme/app_colors.dart';

class LegalPage extends StatelessWidget {
  const LegalPage({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(title: const Text('Confidentialité')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: <Widget>[
          Text(
            'Données personnelles',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Benin Tour fonctionne librement sans création de compte. Vos lieux enregistrés, vos tampons des 12 départements et vos notes personnelles restent stockés localement sur votre téléphone.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 12),
          Text(
            'Si vous connectez votre compte Google, seuls votre identifiant, votre nom, votre adresse e-mail, votre avatar et votre carnet (enregistrés, visites et notes) sont synchronisés sur Cloud Firestore afin de les retrouver sur un autre appareil.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 22),
          Divider(color: palette.hairline, height: 1),
          const SizedBox(height: 22),
          Text(
            'Photographies & cartes',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Les fonds cartographiques sont fournis par les contributeurs OpenStreetMap et CARTO. Les photographies proviennent de Wikimedia Commons sous licences libres Creative Commons avec mention du crédit au bas de chaque fiche.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 22),
          Divider(color: palette.hairline, height: 1),
          const SizedBox(height: 22),
          Text(
            'Contact & suppression',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Pour toute demande de suppression de compte ou correction sur une fiche, écrivez à ${AppConstants.contactEmail}.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
