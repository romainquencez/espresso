INSERT INTO source(url, title, description) VALUES
    (
        'https://www.franceinfo.fr',
        'franceinfo',
        'Actualités en temps réel et info en direct'
    );

INSERT INTO feed(title, url, source_id) VALUES
(
    'Les titres',
    'https://www.franceinfo.fr/titres.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Vidéos',
    'https://www.franceinfo.fr/videos.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Diaporamas',
    'https://www.franceinfo.fr/en-image.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'France',
    'https://www.franceinfo.fr/france.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Politique',
    'https://www.franceinfo.fr/politique.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Société',
    'https://www.franceinfo.fr/societe.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Faits divers',
    'https://www.franceinfo.fr/faits-divers.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Justice',
    'https://www.franceinfo.fr/societe/justice.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Monde',
    'https://www.franceinfo.fr/monde.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Afrique',
    'https://www.franceinfo.fr/monde/afrique.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Amériques',
    'https://www.franceinfo.fr/monde/ameriques.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Asie-Pacifique',
    'https://www.franceinfo.fr/monde/asie.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Europe',
    'https://www.franceinfo.fr/monde/europe.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Proche-Orient',
    'https://www.franceinfo.fr/monde/proche-orient.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Environnement',
    'https://www.franceinfo.fr/environnement.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Économie',
    'https://www.franceinfo.fr/economie.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Tendances',
    'https://www.franceinfo.fr/economie/tendances.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Entreprises',
    'https://www.franceinfo.fr/economie/entreprises.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Marchés',
    'https://www.franceinfo.fr/economie/bourse/marches.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Immobilier',
    'https://www.franceinfo.fr/economie/immobilier.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Sports',
    'https://www.franceinfo.fr/sports.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Foot',
    'https://www.franceinfo.fr/sports/foot.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Rugby',
    'https://www.franceinfo.fr/sports/rugby.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Formule 1',
    'https://www.franceinfo.fr/sports/auto-moto/formule-1.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Découvertes',
    'https://www.franceinfo.fr/decouverte.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Sciences',
    'https://www.franceinfo.fr/sciences.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Santé',
    'https://www.franceinfo.fr/sante.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Animaux',
    'https://www.franceinfo.fr/animaux.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Culture',
    'https://www.franceinfo.fr/culture.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Médias',
    'https://www.franceinfo.fr/economie/medias.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Cinéma',
    'https://www.franceinfo.fr/culture/cinema.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Musique',
    'https://www.franceinfo.fr/culture/musique.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Expos',
    'https://www.franceinfo.fr/culture/arts-expos.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
),
(
    'Internet',
    'https://www.franceinfo.fr/internet.rss',
    (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
);
