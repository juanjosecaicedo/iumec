/// The headline and the line below of last week's result.
(String, String) leagueOutcomeWords(String result) => switch (result) {
      'promoted' => ('¡Subiste a la Liga {name}!', 'Terminaste en el puesto {pos}. Esta semana compites en una división más alta.'),
      'demoted' => ('Esta semana vuelves a la Liga {name}', 'Cada semana es una nueva oportunidad. Responde a diario y vuelve a subir.'),
      _ => ('Sigues en la Liga {name}', 'Terminaste en el puesto {pos}. ¡A por el ascenso esta semana!'),
    };
