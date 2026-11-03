-- création des catégories
CREATE TABLE IF NOT EXISTS category (
    id    UUID DEFAULT uuidv7() PRIMARY KEY,
    title VARCHAR(100),
    "order" INT
);

INSERT INTO category(title, "order") VALUES
    ('Actualité', 0),
    ('Culture', 1),
    ('Sports', 2),
    ('Technologie', 3),
    ('IA', 4),
    ('Economie', 5),
    ('Ecologie', 6),
    ('Politique', 7),
    -- Régions
    ('Auvergne-Rhône-Alpes', 8),
    ('Bourgogne Franche-Comté', 9),
    ('Bretagne', 10),
    ('Centre-Val de Loire', 11),
    ('Corse', 12),
    ('Grand Est', 13),
    ('Hauts-de-France', 14),
    ('Île-de-France', 15),
    ('Normandie', 16),
    ('Nouvelle-Aquitaine', 17),
    ('Occitanie', 18),
    ('Pays de la Loire', 19),
    ('Provence-Alpes-Côte d''Azur', 20);

ALTER TABLE feed
    ADD COLUMN category_id UUID,
    ADD FOREIGN KEY (category_id) REFERENCES category ("id") ON DELETE SET NULL;

-- Nouvelles sources
INSERT INTO source(url, title, description) VALUES
    (
        'https://www.telerama.fr',
        'Télérama',
        'Culture, cinéma, séries, musique, livres, télévision et radio'
    ),
    (
        'https://www.lesinrocks.com',
        'Les Inrocks',
        'Musique, cinéma, livres, séries et société'
    ),
    (
        'https://rmcsport.bfmtv.com',
        'RMC Sport',
        'Toute l''actualité du sport en direct'
    ),
    (
        'https://www.numerama.com',
        'Numerama',
        'Actualité tech, sciences, cyberguerre, mobilité et pop culture'
    ),
    (
        'https://next.ink',
        'Next',
        'Le média indépendant du numérique'
    ),
    (
        'https://www.frandroid.com',
        'Frandroid',
        'Actualité high-tech, smartphones, véhicules électriques et tests'
    ),
    (
        'https://www.01net.com',
        '01net',
        'Actualités, tests et guides high-tech'
    ),
    (
        'https://www.actuia.com',
        'ActuIA',
        'Le média de l''intelligence artificielle'
    ),
    (
        'https://www.lemondeinformatique.fr',
        'Le Monde Informatique',
        'Actualités IT pour les professionnels'
    ),
    (
        'https://www.latribune.fr',
        'La Tribune',
        'Actualité économique, financière et boursière'
    ),
    (
        'https://www.alternatives-economiques.fr',
        'Alternatives Économiques',
        'Le magazine de l''économie et de la société'
    ),
    (
        'https://reporterre.net',
        'Reporterre',
        'Le média de l''écologie'
    ),
    (
        'https://vert.eco',
        'Vert',
        'Le média qui annonce la couleur : actualité du climat et de l''écologie'
    ),
    (
        'https://www.novethic.fr',
        'Novethic',
        'Le média expert de l''économie responsable'
    ),
    (
        'https://www.publicsenat.fr',
        'Public Sénat',
        'La chaîne parlementaire du Sénat : politique et débats'
    ),
    (
        'https://www.lcp.fr',
        'LCP',
        'La chaîne parlementaire de l''Assemblée nationale'
    ),
    (
        'https://france3-regions.francetvinfo.fr',
        'France 3 Régions',
        'L''actualité des régions de France'
    ),
    (
        'https://actu.fr',
        'actu.fr',
        'L''actualité locale de votre région'
    ),
    (
        'https://www.ledauphine.com',
        'Le Dauphiné Libéré',
        'L''actualité de l''Isère, de la Savoie, de la Haute-Savoie, de la Drôme et de l''Ardèche'
    ),
    (
        'https://www.lyoncapitale.fr',
        'Lyon Capitale',
        'L''actualité de Lyon et de la métropole'
    ),
    (
        'https://www.estrepublicain.fr',
        'L''Est Républicain',
        'L''actualité de la Lorraine et de la Franche-Comté'
    ),
    (
        'https://www.lejsl.com',
        'Le Journal de Saône-et-Loire',
        'L''actualité de la Saône-et-Loire (71)'
    ),
    (
        'https://www.dna.fr',
        'Dernières Nouvelles d''Alsace',
        'L''actualité de Strasbourg et du Bas-Rhin'
    ),
    (
        'https://www.lalsace.fr',
        'L''Alsace',
        'L''actualité de Mulhouse, Colmar et du Haut-Rhin'
    ),
    (
        'https://www.republicain-lorrain.fr',
        'Le Républicain Lorrain',
        'L''actualité de Metz et de la Moselle'
    ),
    (
        'https://www.ouest-france.fr',
        'Ouest-France',
        'L''actualité en direct, en continu et en images'
    ),
    (
        'https://www.magcentre.fr',
        'Magcentre',
        'L''information en région Centre-Val de Loire'
    ),
    (
        'https://www.corsenetinfos.corsica',
        'Corse Net Infos',
        'Le site de l''information corse'
    ),
    (
        'https://www.leparisien.fr',
        'Le Parisien',
        'L''actualité de Paris et de l''Île-de-France'
    ),
    (
        'https://www.sudouest.fr',
        'Sud Ouest',
        'L''actualité de Bordeaux et du Sud-Ouest'
    ),
    (
        'https://www.charentelibre.fr',
        'Charente Libre',
        'L''actualité d''Angoulême et de la Charente'
    ),
    (
        'https://www.ladepeche.fr',
        'La Dépêche du Midi',
        'L''actualité de Toulouse et de l''Occitanie'
    ),
    (
        'https://www.midilibre.fr',
        'Midi Libre',
        'L''actualité de Montpellier, du Gard, de l''Hérault, de l''Aveyron et de la Lozère'
    ),
    (
        'https://www.lindependant.fr',
        'L''Indépendant',
        'L''actualité de Perpignan, des Pyrénées-Orientales et de l''Aude'
    ),
    (
        'https://www.nicematin.com',
        'Nice-Matin',
        'L''actualité de Nice et des Alpes-Maritimes'
    );

-- Nouveaux flux
INSERT INTO feed(title, url, source_id) VALUES
    (
        'Culture',
        'https://www.lemonde.fr/culture/rss_full.xml',
        (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
    ),
    (
        'Culture',
        'https://www.franceinfo.fr/culture.rss',
        (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
    ),
    (
        'Culture',
        'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/culture/?outputType=xml',
        (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
    ),
    (
        'A la une',
        'https://www.telerama.fr/rss/une.xml',
        (SELECT id FROM source WHERE url = 'https://www.telerama.fr')
    ),
    (
        'A la une',
        'https://www.lesinrocks.com/feed/',
        (SELECT id FROM source WHERE url = 'https://www.lesinrocks.com')
    ),
    (
        'Sport',
        'https://www.lemonde.fr/sport/rss_full.xml',
        (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
    ),
    (
        'Sports',
        'https://www.franceinfo.fr/sports.rss',
        (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
    ),
    (
        'Sport',
        'https://www.lefigaro.fr/rss/figaro_sport.xml',
        (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
    ),
    (
        'Sport',
        'https://www.20minutes.fr/feeds/rss-sport.xml',
        (SELECT id FROM source WHERE url = 'https://www.20minutes.fr')
    ),
    (
        'Fil sport',
        'https://rmcsport.bfmtv.com/rss/fil-sport/',
        (SELECT id FROM source WHERE url = 'https://rmcsport.bfmtv.com')
    ),
    (
        'Pixels',
        'https://www.lemonde.fr/pixels/rss_full.xml',
        (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
    ),
    (
        'A la une',
        'https://www.numerama.com/feed/',
        (SELECT id FROM source WHERE url = 'https://www.numerama.com')
    ),
    (
        'A la une',
        'https://next.ink/feed/',
        (SELECT id FROM source WHERE url = 'https://next.ink')
    ),
    (
        'A la une',
        'https://www.frandroid.com/feed',
        (SELECT id FROM source WHERE url = 'https://www.frandroid.com')
    ),
    (
        'A la une',
        'https://www.01net.com/feed/',
        (SELECT id FROM source WHERE url = 'https://www.01net.com')
    ),
    (
        'Intelligence artificielle',
        'https://www.lemonde.fr/intelligence-artificielle/rss_full.xml',
        (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
    ),
    (
        'Intelligence artificielle',
        'https://www.franceinfo.fr/internet/intelligence-artificielle.rss',
        (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
    ),
    (
        'Intelligence artificielle',
        'https://www.bfmtv.com/rss/tech/intelligence-artificielle/',
        (SELECT id FROM source WHERE url = 'https://www.bfmtv.com')
    ),
    (
        'A la une',
        'https://www.actuia.com/feed/',
        (SELECT id FROM source WHERE url = 'https://www.actuia.com')
    ),
    (
        'Intelligence artificielle',
        'https://www.lemondeinformatique.fr/flux-rss/thematique/intelligence-artificielle/rss.xml',
        (SELECT id FROM source WHERE url = 'https://www.lemondeinformatique.fr')
    ),
    (
        'Économie',
        'https://www.lemonde.fr/economie/rss_full.xml',
        (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
    ),
    (
        'Économie',
        'https://www.franceinfo.fr/economie.rss',
        (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
    ),
    (
        'Économie',
        'https://www.bfmtv.com/rss/economie/',
        (SELECT id FROM source WHERE url = 'https://www.bfmtv.com')
    ),
    (
        'A la une',
        'https://www.latribune.fr/feed.xml',
        (SELECT id FROM source WHERE url = 'https://www.latribune.fr')
    ),
    (
        'A la une',
        'https://www.alternatives-economiques.fr/rss.xml',
        (SELECT id FROM source WHERE url = 'https://www.alternatives-economiques.fr')
    ),
    (
        'Planète',
        'https://www.lemonde.fr/planete/rss_full.xml',
        (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
    ),
    (
        'Environnement',
        'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/environnement/?outputType=xml',
        (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
    ),
    (
        'A la une',
        'https://reporterre.net/spip.php?page=backend',
        (SELECT id FROM source WHERE url = 'https://reporterre.net')
    ),
    (
        'A la une',
        'https://vert.eco/feed',
        (SELECT id FROM source WHERE url = 'https://vert.eco')
    ),
    (
        'A la une',
        'https://www.novethic.fr/feed',
        (SELECT id FROM source WHERE url = 'https://www.novethic.fr')
    ),
    (
        'Politique',
        'https://www.lemonde.fr/politique/rss_full.xml',
        (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
    ),
    (
        'Politique',
        'https://www.franceinfo.fr/politique.rss',
        (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
    ),
    (
        'Politique',
        'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/politique/?outputType=xml',
        (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
    ),
    (
        'A la une',
        'https://www.publicsenat.fr/rss',
        (SELECT id FROM source WHERE url = 'https://www.publicsenat.fr')
    ),
    (
        'A la une',
        'https://www.lcp.fr/rss.xml',
        (SELECT id FROM source WHERE url = 'https://www.lcp.fr')
    ),
    (
        'Auvergne-Rhône-Alpes',
        'https://france3-regions.francetvinfo.fr/auvergne-rhone-alpes/rss',
        (SELECT id FROM source WHERE url = 'https://france3-regions.francetvinfo.fr')
    ),
    (
        'A la une',
        'https://www.ledauphine.com/rss',
        (SELECT id FROM source WHERE url = 'https://www.ledauphine.com')
    ),
    (
        'A la une',
        'https://www.lyoncapitale.fr/feed/',
        (SELECT id FROM source WHERE url = 'https://www.lyoncapitale.fr')
    ),
    (
        'Lyon',
        'https://www.bfmtv.com/rss/lyon/',
        (SELECT id FROM source WHERE url = 'https://www.bfmtv.com')
    ),
    (
        'Lyon',
        'https://www.20minutes.fr/feeds/rss-lyon.xml',
        (SELECT id FROM source WHERE url = 'https://www.20minutes.fr')
    ),
    (
        'Bourgogne-Franche-Comté',
        'https://france3-regions.francetvinfo.fr/bourgogne-franche-comte/rss',
        (SELECT id FROM source WHERE url = 'https://france3-regions.francetvinfo.fr')
    ),
    (
        'Besançon',
        'https://www.estrepublicain.fr/edition-besancon/rss',
        (SELECT id FROM source WHERE url = 'https://www.estrepublicain.fr')
    ),
    (
        'A la une',
        'https://www.lejsl.com/rss',
        (SELECT id FROM source WHERE url = 'https://www.lejsl.com')
    ),
    (
        'Bretagne',
        'https://france3-regions.francetvinfo.fr/bretagne/rss',
        (SELECT id FROM source WHERE url = 'https://france3-regions.francetvinfo.fr')
    ),
    (
        'A la une',
        'https://www.ouest-france.fr/rss/une',
        (SELECT id FROM source WHERE url = 'https://www.ouest-france.fr')
    ),
    (
        'Bretagne',
        'https://actu.fr/bretagne/rss.xml',
        (SELECT id FROM source WHERE url = 'https://actu.fr')
    ),
    (
        'Rennes',
        'https://www.20minutes.fr/feeds/rss-rennes.xml',
        (SELECT id FROM source WHERE url = 'https://www.20minutes.fr')
    ),
    (
        'Centre-Val de Loire',
        'https://france3-regions.francetvinfo.fr/centre-val-de-loire/rss',
        (SELECT id FROM source WHERE url = 'https://france3-regions.francetvinfo.fr')
    ),
    (
        'Centre-Val de Loire',
        'https://actu.fr/centre-val-de-loire/rss.xml',
        (SELECT id FROM source WHERE url = 'https://actu.fr')
    ),
    (
        'A la une',
        'https://www.magcentre.fr/feed/',
        (SELECT id FROM source WHERE url = 'https://www.magcentre.fr')
    ),
    (
        'Corse',
        'https://france3-regions.francetvinfo.fr/corse/rss',
        (SELECT id FROM source WHERE url = 'https://france3-regions.francetvinfo.fr')
    ),
    (
        'A la une',
        'https://www.corsenetinfos.corsica/xml/syndication.rss',
        (SELECT id FROM source WHERE url = 'https://www.corsenetinfos.corsica')
    ),
    (
        'Grand Est',
        'https://france3-regions.francetvinfo.fr/grand-est/rss',
        (SELECT id FROM source WHERE url = 'https://france3-regions.francetvinfo.fr')
    ),
    (
        'A la une',
        'https://www.estrepublicain.fr/rss',
        (SELECT id FROM source WHERE url = 'https://www.estrepublicain.fr')
    ),
    (
        'A la une',
        'https://www.dna.fr/rss',
        (SELECT id FROM source WHERE url = 'https://www.dna.fr')
    ),
    (
        'A la une',
        'https://www.lalsace.fr/rss',
        (SELECT id FROM source WHERE url = 'https://www.lalsace.fr')
    ),
    (
        'A la une',
        'https://www.republicain-lorrain.fr/rss',
        (SELECT id FROM source WHERE url = 'https://www.republicain-lorrain.fr')
    ),
    (
        'Hauts-de-France',
        'https://france3-regions.francetvinfo.fr/hauts-de-france/rss',
        (SELECT id FROM source WHERE url = 'https://france3-regions.francetvinfo.fr')
    ),
    (
        'Hauts-de-France',
        'https://actu.fr/hauts-de-france/rss.xml',
        (SELECT id FROM source WHERE url = 'https://actu.fr')
    ),
    (
        'Grand Lille',
        'https://www.bfmtv.com/rss/grand-lille/',
        (SELECT id FROM source WHERE url = 'https://www.bfmtv.com')
    ),
    (
        'Lille',
        'https://www.20minutes.fr/feeds/rss-lille.xml',
        (SELECT id FROM source WHERE url = 'https://www.20minutes.fr')
    ),
    (
        'Paris Île-de-France',
        'https://france3-regions.francetvinfo.fr/paris-ile-de-france/rss',
        (SELECT id FROM source WHERE url = 'https://france3-regions.francetvinfo.fr')
    ),
    (
        'Île-de-France',
        'https://actu.fr/ile-de-france/rss.xml',
        (SELECT id FROM source WHERE url = 'https://actu.fr')
    ),
    (
        'Paris',
        'https://www.leparisien.fr/paris-75/rss.xml',
        (SELECT id FROM source WHERE url = 'https://www.leparisien.fr')
    ),
    (
        'Paris',
        'https://www.bfmtv.com/rss/paris/',
        (SELECT id FROM source WHERE url = 'https://www.bfmtv.com')
    ),
    (
        'Paris',
        'https://www.20minutes.fr/feeds/rss-paris.xml',
        (SELECT id FROM source WHERE url = 'https://www.20minutes.fr')
    ),
    (
        'Normandie',
        'https://france3-regions.francetvinfo.fr/normandie/rss',
        (SELECT id FROM source WHERE url = 'https://france3-regions.francetvinfo.fr')
    ),
    (
        'Normandie',
        'https://actu.fr/normandie/rss.xml',
        (SELECT id FROM source WHERE url = 'https://actu.fr')
    ),
    (
        'Normandie',
        'https://www.bfmtv.com/rss/normandie/',
        (SELECT id FROM source WHERE url = 'https://www.bfmtv.com')
    ),
    (
        'Nouvelle-Aquitaine',
        'https://france3-regions.francetvinfo.fr/nouvelle-aquitaine/rss',
        (SELECT id FROM source WHERE url = 'https://france3-regions.francetvinfo.fr')
    ),
    (
        'A la une',
        'https://www.sudouest.fr/rss.xml',
        (SELECT id FROM source WHERE url = 'https://www.sudouest.fr')
    ),
    (
        'A la une',
        'https://www.charentelibre.fr/rss.xml',
        (SELECT id FROM source WHERE url = 'https://www.charentelibre.fr')
    ),
    (
        'Bordeaux',
        'https://www.20minutes.fr/feeds/rss-bordeaux.xml',
        (SELECT id FROM source WHERE url = 'https://www.20minutes.fr')
    ),
    (
        'Occitanie',
        'https://france3-regions.francetvinfo.fr/occitanie/rss',
        (SELECT id FROM source WHERE url = 'https://france3-regions.francetvinfo.fr')
    ),
    (
        'A la une',
        'https://www.ladepeche.fr/rss.xml',
        (SELECT id FROM source WHERE url = 'https://www.ladepeche.fr')
    ),
    (
        'A la une',
        'https://www.midilibre.fr/rss.xml',
        (SELECT id FROM source WHERE url = 'https://www.midilibre.fr')
    ),
    (
        'A la une',
        'https://www.lindependant.fr/rss.xml',
        (SELECT id FROM source WHERE url = 'https://www.lindependant.fr')
    ),
    (
        'Toulouse',
        'https://www.20minutes.fr/feeds/rss-toulouse.xml',
        (SELECT id FROM source WHERE url = 'https://www.20minutes.fr')
    ),
    (
        'Pays de la Loire',
        'https://france3-regions.francetvinfo.fr/pays-de-la-loire/rss',
        (SELECT id FROM source WHERE url = 'https://france3-regions.francetvinfo.fr')
    ),
    (
        'Pays de la Loire',
        'https://actu.fr/pays-de-la-loire/rss.xml',
        (SELECT id FROM source WHERE url = 'https://actu.fr')
    ),
    (
        'Nantes',
        'https://www.20minutes.fr/feeds/rss-nantes.xml',
        (SELECT id FROM source WHERE url = 'https://www.20minutes.fr')
    ),
    (
        'Provence-Alpes-Côte d''Azur',
        'https://france3-regions.francetvinfo.fr/provence-alpes-cote-d-azur/rss',
        (SELECT id FROM source WHERE url = 'https://france3-regions.francetvinfo.fr')
    ),
    (
        'A la une',
        'https://www.nicematin.com/rss',
        (SELECT id FROM source WHERE url = 'https://www.nicematin.com')
    ),
    (
        'Marseille',
        'https://www.bfmtv.com/rss/marseille/',
        (SELECT id FROM source WHERE url = 'https://www.bfmtv.com')
    ),
    (
        'Nice',
        'https://www.bfmtv.com/rss/nice/',
        (SELECT id FROM source WHERE url = 'https://www.bfmtv.com')
    ),
    (
        'Marseille',
        'https://www.20minutes.fr/feeds/rss-marseille.xml',
        (SELECT id FROM source WHERE url = 'https://www.20minutes.fr')
    )
ON CONFLICT (url) DO NOTHING;

-- Flux dans la catégorie "Actualité"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Actualité')
    WHERE url IN (
        'https://www.franceinfo.fr/titres.rss',
        'https://www.lemonde.fr/rss/plus-lus.xml',
        'https://www.liberation.fr/arc/outboundfeeds/rss-all/?outputType=xml',
        'https://www.lefigaro.fr/rss/figaro_actualites.xml',
        'https://www.20minutes.fr/feeds/rss-une.xml');

-- Flux dans la catégorie "Culture"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Culture')
    WHERE url IN (
        'https://www.lemonde.fr/culture/rss_full.xml',
        'https://www.franceinfo.fr/culture.rss',
        'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/culture/?outputType=xml',
        'https://www.telerama.fr/rss/une.xml',
        'https://www.lesinrocks.com/feed/');

-- Flux dans la catégorie "Sports"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Sports')
    WHERE url IN (
        'https://www.lemonde.fr/sport/rss_full.xml',
        'https://www.franceinfo.fr/sports.rss',
        'https://www.lefigaro.fr/rss/figaro_sport.xml',
        'https://www.20minutes.fr/feeds/rss-sport.xml',
        'https://rmcsport.bfmtv.com/rss/fil-sport/');

-- Flux dans la catégorie "Technologie"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Technologie')
    WHERE url IN (
        'https://www.lemonde.fr/pixels/rss_full.xml',
        'https://www.numerama.com/feed/',
        'https://next.ink/feed/',
        'https://www.frandroid.com/feed',
        'https://www.01net.com/feed/');

-- Flux dans la catégorie "IA"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'IA')
    WHERE url IN (
        'https://www.lemonde.fr/intelligence-artificielle/rss_full.xml',
        'https://www.franceinfo.fr/internet/intelligence-artificielle.rss',
        'https://www.bfmtv.com/rss/tech/intelligence-artificielle/',
        'https://www.actuia.com/feed/',
        'https://www.lemondeinformatique.fr/flux-rss/thematique/intelligence-artificielle/rss.xml');

-- Flux dans la catégorie "Economie"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Economie')
    WHERE url IN (
        'https://www.lemonde.fr/economie/rss_full.xml',
        'https://www.franceinfo.fr/economie.rss',
        'https://www.bfmtv.com/rss/economie/',
        'https://www.latribune.fr/feed.xml',
        'https://www.alternatives-economiques.fr/rss.xml');

-- Flux dans la catégorie "Ecologie"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Ecologie')
    WHERE url IN (
        'https://www.lemonde.fr/planete/rss_full.xml',
        'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/environnement/?outputType=xml',
        'https://reporterre.net/spip.php?page=backend',
        'https://vert.eco/feed',
        'https://www.novethic.fr/feed');

-- Flux dans la catégorie "Politique"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Politique')
    WHERE url IN (
        'https://www.lemonde.fr/politique/rss_full.xml',
        'https://www.franceinfo.fr/politique.rss',
        'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/politique/?outputType=xml',
        'https://www.publicsenat.fr/rss',
        'https://www.lcp.fr/rss.xml');

-- Flux dans la catégorie "Auvergne-Rhône-Alpes"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Auvergne-Rhône-Alpes')
    WHERE url IN (
        'https://france3-regions.francetvinfo.fr/auvergne-rhone-alpes/rss',
        'https://www.ledauphine.com/rss',
        'https://www.lyoncapitale.fr/feed/',
        'https://www.bfmtv.com/rss/lyon/',
        'https://www.20minutes.fr/feeds/rss-lyon.xml');

-- Flux dans la catégorie "Bourgogne Franche-Comté"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Bourgogne Franche-Comté')
    WHERE url IN (
        'https://www.leprogres.fr/rss',
        'https://www.bienpublic.com/rss',
        'https://france3-regions.francetvinfo.fr/bourgogne-franche-comte/rss',
        'https://www.estrepublicain.fr/edition-besancon/rss',
        'https://www.lejsl.com/rss');

-- Flux dans la catégorie "Bretagne"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Bretagne')
    WHERE url IN (
        'https://france3-regions.francetvinfo.fr/bretagne/rss',
        'https://www.ouest-france.fr/rss/une',
        'https://actu.fr/bretagne/rss.xml',
        'https://www.20minutes.fr/feeds/rss-rennes.xml');

-- Flux dans la catégorie "Centre-Val de Loire"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Centre-Val de Loire')
    WHERE url IN (
        'https://france3-regions.francetvinfo.fr/centre-val-de-loire/rss',
        'https://actu.fr/centre-val-de-loire/rss.xml',
        'https://www.magcentre.fr/feed/');

-- Flux dans la catégorie "Corse"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Corse')
    WHERE url IN (
        'https://france3-regions.francetvinfo.fr/corse/rss',
        'https://www.corsenetinfos.corsica/xml/syndication.rss');

-- Flux dans la catégorie "Grand Est"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Grand Est')
    WHERE url IN (
        'https://france3-regions.francetvinfo.fr/grand-est/rss',
        'https://www.estrepublicain.fr/rss',
        'https://www.dna.fr/rss',
        'https://www.lalsace.fr/rss',
        'https://www.republicain-lorrain.fr/rss');

-- Flux dans la catégorie "Hauts-de-France"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Hauts-de-France')
    WHERE url IN (
        'https://france3-regions.francetvinfo.fr/hauts-de-france/rss',
        'https://actu.fr/hauts-de-france/rss.xml',
        'https://www.bfmtv.com/rss/grand-lille/',
        'https://www.20minutes.fr/feeds/rss-lille.xml');

-- Flux dans la catégorie "Île-de-France"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Île-de-France')
    WHERE url IN (
        'https://france3-regions.francetvinfo.fr/paris-ile-de-france/rss',
        'https://actu.fr/ile-de-france/rss.xml',
        'https://www.leparisien.fr/paris-75/rss.xml',
        'https://www.bfmtv.com/rss/paris/',
        'https://www.20minutes.fr/feeds/rss-paris.xml');

-- Flux dans la catégorie "Normandie"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Normandie')
    WHERE url IN (
        'https://france3-regions.francetvinfo.fr/normandie/rss',
        'https://actu.fr/normandie/rss.xml',
        'https://www.bfmtv.com/rss/normandie/');

-- Flux dans la catégorie "Nouvelle-Aquitaine"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Nouvelle-Aquitaine')
    WHERE url IN (
        'https://france3-regions.francetvinfo.fr/nouvelle-aquitaine/rss',
        'https://www.sudouest.fr/rss.xml',
        'https://www.charentelibre.fr/rss.xml',
        'https://www.20minutes.fr/feeds/rss-bordeaux.xml');

-- Flux dans la catégorie "Occitanie"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Occitanie')
    WHERE url IN (
        'https://france3-regions.francetvinfo.fr/occitanie/rss',
        'https://www.ladepeche.fr/rss.xml',
        'https://www.midilibre.fr/rss.xml',
        'https://www.lindependant.fr/rss.xml',
        'https://www.20minutes.fr/feeds/rss-toulouse.xml');

-- Flux dans la catégorie "Pays de la Loire"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Pays de la Loire')
    WHERE url IN (
        'https://france3-regions.francetvinfo.fr/pays-de-la-loire/rss',
        'https://actu.fr/pays-de-la-loire/rss.xml',
        'https://www.20minutes.fr/feeds/rss-nantes.xml');

-- Flux dans la catégorie "Provence-Alpes-Côte d'Azur"
UPDATE feed
    SET category_id = (SELECT id FROM category WHERE title = 'Provence-Alpes-Côte d''Azur')
    WHERE url IN (
        'https://france3-regions.francetvinfo.fr/provence-alpes-cote-d-azur/rss',
        'https://www.nicematin.com/rss',
        'https://www.bfmtv.com/rss/marseille/',
        'https://www.bfmtv.com/rss/nice/',
        'https://www.20minutes.fr/feeds/rss-marseille.xml');
