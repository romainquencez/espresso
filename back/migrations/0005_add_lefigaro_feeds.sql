INSERT INTO source(url, title, description) VALUES
    (
        'https://www.lefigaro.fr',
        'Le Figaro',
        'Actualité en direct, informations France et monde'
    );

INSERT INTO feed(title, url, source_id) VALUES
(
    'La Une',
    'https://www.lefigaro.fr/rss/figaro_actualites.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Flash Actu',
    'https://www.lefigaro.fr/rss/figaro_flash-actu.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Politique',
    'https://www.lefigaro.fr/rss/figaro_politique.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Le Scan Politique',
    'https://www.lefigaro.fr/rss/figaro_politique_le-scan.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Elections',
    'https://www.lefigaro.fr/rss/figaro_elections.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'International',
    'https://www.lefigaro.fr/rss/figaro_international.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Société',
    'https://www.lefigaro.fr/rss/figaro_actualite-france.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Vox',
    'https://www.lefigaro.fr/rss/figaro_vox.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Sciences et Environnement',
    'https://www.lefigaro.fr/rss/figaro_sciences.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Santé',
    'https://www.lefigaro.fr/rss/figaro_sante.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Le Figaro Magazine',
    'https://www.lefigaro.fr/rss/figaro_lefigaromagazine.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Vidéos',
    'https://www.lefigaro.fr/rss/figaro_videos.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Photos',
    'https://www.lefigaro.fr/rss/figaro_photos.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Madame',
    'https://www.lefigaro.fr/rss/madame.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'TVMag',
    'https://www.lefigaro.fr/rss/tvmag.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Etudiant',
    'http://etudiant.lefigaro.fr/rss/figaro_etudiant.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'La Une Eco',
    'https://www.lefigaro.fr/rss/figaro_economie.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Le Scan Eco',
    'https://www.lefigaro.fr/rss/figaro_economie_le-scan-eco.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Le Flash Eco',
    'https://www.lefigaro.fr/rss/figaro_flash-eco.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Sociétés',
    'https://www.lefigaro.fr/rss/figaro_societes.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Médias',
    'https://www.lefigaro.fr/rss/figaro_medias.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Tech & Web',
    'https://www.lefigaro.fr/rss/figaro_secteur_high-tech.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Immobilier',
    'https://www.lefigaro.fr/rss/figaro_immobilier.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Bourse',
    'https://www.lefigaro.fr/rss/figaro_bourse.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Assurance',
    'https://www.lefigaro.fr/rss/figaro_assurance.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Retraite',
    'https://www.lefigaro.fr/rss/figaro_retraite.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Placement',
    'https://www.lefigaro.fr/rss/figaro_placement.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Impôts',
    'https://www.lefigaro.fr/rss/figaro_impots.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Consommation',
    'https://www.lefigaro.fr/rss/figaro_conso.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Emploi',
    'https://www.lefigaro.fr/rss/figaro_emploi.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Finance Perso',
    'https://www.lefigaro.fr/rss/figaro_finances-perso.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Management',
    'https://www.lefigaro.fr/rss/figaro_management.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'La Une Culture',
    'https://www.lefigaro.fr/rss/figaro_culture.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Cinéma',
    'https://www.lefigaro.fr/rss/figaro_cinema.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Musique',
    'https://www.lefigaro.fr/rss/figaro_musique.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Livres',
    'https://www.lefigaro.fr/rss/figaro_livres.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Théâtre',
    'https://www.lefigaro.fr/rss/figaro_theatre.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Arts et Expositions',
    'https://www.lefigaro.fr/rss/figaro_arts-expositions.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Histoire',
    'https://www.lefigaro.fr/rss/figaro_histoire.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'La Une Art de vivre',
    'https://www.lefigaro.fr/rss/figaro_lifestyle.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Automobile',
    'https://www.lefigaro.fr/rss/figaro_automobile.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Gastronomie',
    'https://www.lefigaro.fr/rss/figaro_gastronomie.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Sortir à Paris',
    'https://www.lefigaro.fr/rss/figaro_sortir-paris.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Vins',
    'https://www.lefigaro.fr/rss/figaro_vins.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Voyages',
    'https://www.lefigaro.fr/rss/figaro_voyages.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Jardin',
    'https://www.lefigaro.fr/rss/figaro_jardin.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'La Une Style',
    'https://www.lefigaro.fr/rss/figaro_style.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Horlogerie',
    'https://www.lefigaro.fr/rss/figaro_horlogerie.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Industrie de la mode',
    'https://www.lefigaro.fr/rss/figaro_industrie-mode.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Mode Homme',
    'https://www.lefigaro.fr/rss/figaro_mode-homme.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'La Une Sport',
    'https://www.lefigaro.fr/rss/figaro_sport.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Football',
    'https://www.lefigaro.fr/rss/figaro_football.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Transferts',
    'https://www.lefigaro.fr/rss/figaro_football-transfert.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Rugby',
    'https://www.lefigaro.fr/rss/figaro_rugby.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Tennis',
    'https://www.lefigaro.fr/rss/figaro_tennis.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Formule 1',
    'https://www.lefigaro.fr/rss/figaro_formule-1.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Basket',
    'https://www.lefigaro.fr/rss/figaro_basket.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Jeux Olympiques',
    'https://www.lefigaro.fr/rss/figaro_jeux-olympiques.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Cyclisme',
    'https://www.lefigaro.fr/rss/figaro_cyclisme.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Voile',
    'https://www.lefigaro.fr/rss/figaro_voile.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Golf',
    'https://www.lefigaro.fr/rss/figaro_golf.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
),
(
    'Handball',
    'https://www.lefigaro.fr/rss/figaro_handball.xml',
    (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
);
