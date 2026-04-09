INSERT INTO source(url, title, description) VALUES
    (
        'https://www.leprogres.fr',
        'Le Progrès',
        'Actualités Lyon, Saint-Etienne, Rhône, Loire, Ain, Haute-Loire, Jura'
    );

INSERT INTO feed(title, url, source_id) VALUES
(
    'A la Une',
    'https://www.leprogres.fr/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Rhône',
    'https://www.leprogres.fr/rhone/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Lyon / Villeurbanne',
    'https://www.leprogres.fr/edition-lyon-villeurbanne/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Villefranche et Beaujolais',
    'https://www.leprogres.fr/edition-villefranche/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Tarare et sa région',
    'https://www.leprogres.fr/edition-tarare/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Ouest Lyonnais',
    'https://www.leprogres.fr/edition-ouest-lyonnais/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Est Lyonnais',
    'https://www.leprogres.fr/edition-est-lyonnais/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Sud Lyonnais',
    'https://www.leprogres.fr/edition-sud-lyonnais/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Loire',
    'https://www.leprogres.fr/loire/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Saint-Etienne / Gier / Ondaine',
    'https://www.leprogres.fr/edition-loire-sud/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Le Roannais',
    'https://www.leprogres.fr/edition-loire-nord/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Le Forez',
    'https://www.leprogres.fr/edition-loire-centre/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Haute-Loire',
    'https://www.leprogres.fr/haute-loire/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Le Puy-en-Velay, Yssingeaux, Monistrol et sa région',
    'https://www.leprogres.fr/edition-haute-loire/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Ain',
    'https://www.leprogres.fr/ain/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Bugey et Haut-Bugey',
    'https://www.leprogres.fr/edition-ain-est/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Bresse / Dombes / Val de Saône / Côtière',
    'https://www.leprogres.fr/edition-ain-ouest/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Jura',
    'https://www.leprogres.fr/jura/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Lons-le-Saunier et Jura Sud',
    'https://www.leprogres.fr/edition-jura-sud/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Dole et Jura Nord',
    'https://www.leprogres.fr/edition-jura-nord/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'France - Monde',
    'https://www.leprogres.fr/france-monde/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Faits divers',
    'https://www.leprogres.fr/faits-divers-justice/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Politique',
    'https://www.leprogres.fr/politique/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Économie',
    'https://www.leprogres.fr/economie/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Environnement',
    'https://www.leprogres.fr/environnement/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Culture - Loisirs',
    'https://www.leprogres.fr/culture-loisirs/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'ASSE',
    'https://www.leprogres.fr/sport/asse-as-saint-etienne-football/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'OL',
    'https://www.leprogres.fr/sport/ol-olympique-lyonnais-football/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Football',
    'https://www.leprogres.fr/sport/football/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Rugby',
    'https://www.leprogres.fr/sport/rugby/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Lifestyle',
    'https://www.leprogres.fr/magazine-lifestyle/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Automobile',
    'https://www.leprogres.fr/magazine-automobile/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Santé',
    'https://www.leprogres.fr/magazine-sante/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
),
(
    'Immobilier',
    'https://www.leprogres.fr/magazine-immobilier/rss',
    (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
);
