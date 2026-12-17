import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../models/registro_animal.dart';

/// Ícone de cada espécie (o Material Icons não tem gato).
FaIconData iconeDaEspecie(Especie especie) => switch (especie) {
      Especie.cao => FontAwesomeIcons.dog,
      Especie.gato => FontAwesomeIcons.cat,
    };
