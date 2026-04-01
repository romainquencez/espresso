INSERT INTO source(url, title, description) VALUES
    (
        'https://www.lemonde.fr',
        'Le Monde',
        ' Actualités et Infos en France et dans le monde'
    )
ON CONFLICT DO NOTHING;

INSERT INTO feed(title, url, source_id) VALUES
    (
        'A la une',
            'https://www.lemonde.fr/rss/une.xml',
        (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
    ),
    (
        'En continu',
            'https://www.lemonde.fr/rss/en_continu.xml',
        (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
    ),
    (
        'Vidéos',
            'https://www.lemonde.fr/videos/rss_full.xml',
        (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
    ),
    (
        'Portfolios',
            'https://www.lemonde.fr/photo/rss_full.xml',
        (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
    )
ON CONFLICT DO NOTHING;

--     ('https://www.lemonde.fr/rss/une.xml'),
--     ('https://www.lepoint.fr/arc/outboundfeeds/rss/category/monde/'),
--     ('https://rss.nytimes.com/services/xml/rss/nyt/HomePage.xml'),
--     ('https://www.frandroid.com/feed'),
--     ('https://www.clubic.com/feed/rss'),
--     ('https://www.lefigaro.fr/rss/figaro_actualites.xml'),
--     ('https://www.franceinfo.fr/titres.rss'),
--     ('https://www.liberation.fr/arc/outboundfeeds/rss-all/?outputType=xml'),
--     ('https://www.lesoir.be/rss/2/cible_principale'),
--     ('https://feeds.feedburner.com/actu/dDcd'),
--     ('https://www.bfmtv.com/rss/news-24-7/'),
--     ('https://www.cnews.fr/rss.xml'),
--     ('https://www.france24.com/fr/rss'),
--     ('https://www.la-croix.com/feeds/rss/site.xml'),
--     ('https://www.blogdumoderateur.com/feed/');
