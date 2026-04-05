INSERT INTO source(url, title, description) VALUES
    (
        'https://www.liberation.fr',
        'Libération',
        ' Actualité en direct, infos en France et dans le monde'
    );

INSERT INTO feed(title, url, source_id) VALUES
(
    'Tous les articles',
    'https://www.liberation.fr/arc/outboundfeeds/rss-all/?outputType=xml',
    (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
),
(
    'Politique',
    'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/politique/?outputType=xml',
    (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
),
(
    'International',
    'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/international/?outputType=xml',
    (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
),
(
    'CheckNews',
    'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/checknews/?outputType=xml',
    (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
),
(
    'Culture',
    'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/culture/?outputType=xml',
    (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
),
(
    'Idées et Débats',
    'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/idees-et-debats/?outputType=xml',
    (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
),
(
    'Société',
    'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/societe/?outputType=xml',
    (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
),
(
    'Environnement',
    'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/environnement/?outputType=xml',
    (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
),
(
    'Economie',
    'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/economie/?outputType=xml',
    (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
),
(
    'Lifestyle',
    'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/lifestyle/?outputType=xml',
    (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
),
(
    'Portraits',
    'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/portraits/?outputType=xml',
    (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
),
(
    'Sports',
    'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/sports/?outputType=xml',
    (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
),
(
    'Sciences',
    'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/sciences/?outputType=xml',
    (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
),
(
    'Forums & événements',
    'https://www.liberation.fr/arc/outboundfeeds/rss-all/category/forums/?outputType=xml',
    (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
),
(
    'A la une',
    'https://www.liberation.fr/arc/outboundfeeds/rss-all/collection/accueil-une/?outputType=xml',
    (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
);
