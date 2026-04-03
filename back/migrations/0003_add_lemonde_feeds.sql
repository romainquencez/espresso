INSERT INTO feed(title, url, source_id) VALUES
(
    'Les plus lus',
    'https://www.lemonde.fr/rss/plus-lus.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Les plus partagés',
    'https://www.lemonde.fr/rss/plus-partages.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Médias',
    'https://www.lemonde.fr/actualite-medias/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Environnement',
    'https://www.lemonde.fr/afrique-climat-et-environnement/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Afrique',
    'https://www.lemonde.fr/afrique/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Agriculture',
    'https://www.lemonde.fr/agriculture/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Amériques',
    'https://www.lemonde.fr/ameriques/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Argent',
    'https://www.lemonde.fr/argent/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Arts',
    'https://www.lemonde.fr/arts/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Asie Pacifique',
    'https://www.lemonde.fr/asie-pacifique/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Basket',
    'https://www.lemonde.fr/basket/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Biologie',
    'https://www.lemonde.fr/biologie/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Campus',
    'https://www.lemonde.fr/campus/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Chroniques',
    'https://www.lemonde.fr/chroniques/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Cinéma',
    'https://www.lemonde.fr/cinema/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Climat',
    'https://www.lemonde.fr/climat/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Culture',
    'https://www.lemonde.fr/culture/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Culture web',
    'https://www.lemonde.fr/cultures-web/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Cyclisme',
    'https://www.lemonde.fr/cyclisme/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Économie française',
    'https://www.lemonde.fr/economie-francaise/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Économie',
    'https://www.lemonde.fr/economie/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Éditoriaux',
    'https://www.lemonde.fr/editoriaux/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Éducation',
    'https://www.lemonde.fr/education/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Emploi',
    'https://www.lemonde.fr/emploi/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Entreprises',
    'https://www.lemonde.fr/entreprises/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Espace',
    'https://www.lemonde.fr/espace/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'États-Unis',
    'https://www.lemonde.fr/etats-unis/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Europe',
    'https://www.lemonde.fr/europe/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Football',
    'https://www.lemonde.fr/football/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Gastronomie',
    'https://www.lemonde.fr/gastronomie/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Guides d''achat',
    'https://www.lemonde.fr/guides-d-achat/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Opinions',
    'https://www.lemonde.fr/idees/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Immobilier',
    'https://www.lemonde.fr/immobilier/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Industrie',
    'https://www.lemonde.fr/industrie/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'International',
    'https://www.lemonde.fr/international/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Jeux vidéo',
    'https://www.lemonde.fr/jeux-video/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Justice',
    'https://www.lemonde.fr/justice/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Le Monde & Vous',
    'https://www.lemonde.fr/le-monde-et-vous/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Les décodeurs',
    'https://www.lemonde.fr/les-decodeurs/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Recettes du Monde',
    'https://www.lemonde.fr/les-recettes-du-monde/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Le Monde des livres',
    'https://www.lemonde.fr/livres/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'M le mag',
    'https://www.lemonde.fr/m-le-mag/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'L''époque',
    'https://www.lemonde.fr/m-perso/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Styles',
    'https://www.lemonde.fr/m-styles/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Médecine',
    'https://www.lemonde.fr/medecine/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Musiques',
    'https://www.lemonde.fr/musiques/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Physique',
    'https://www.lemonde.fr/physique/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Pixels',
    'https://www.lemonde.fr/pixels/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Planète',
    'https://www.lemonde.fr/planete/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Police',
    'https://www.lemonde.fr/police/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Politique',
    'https://www.lemonde.fr/politique/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Proche-Orient',
    'https://www.lemonde.fr/proche-orient/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Royaume-Uni',
    'https://www.lemonde.fr/royaume-uni/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Rugby',
    'https://www.lemonde.fr/rugby/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Santé',
    'https://www.lemonde.fr/sante/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Scènes',
    'https://www.lemonde.fr/scenes/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Sciences',
    'https://www.lemonde.fr/sciences/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Sexo',
    'https://www.lemonde.fr/sexo/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Société',
    'https://www.lemonde.fr/societe/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Sport',
    'https://www.lemonde.fr/sport/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Télévision et radio',
    'https://www.lemonde.fr/televisions-radio/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Tennis',
    'https://www.lemonde.fr/tennis/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
),
(
    'Tribunes',
    'https://www.lemonde.fr/tribunes/rss_full.xml',
    (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
);
