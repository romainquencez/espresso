DELETE FROM feed;

INSERT INTO source(url, title, description) VALUES
    (
        'https://www.lexpress.fr',
        'L''Express',
        'Information à la Une : l''actualité et l''information en direct sur LExpress.fr. Infos politiques, internationales, économiques, sportives et culturelles.'
    ),
    (
        'https://www.bfmtv.com',
        'BFMTV',
        'Actualités en continu et info en direct : politique, société, économie, international, tech, sport et régions'
    ),
    (
        'https://www.rfi.fr',
        'RFI',
        'Radio France Internationale : actualité française et internationale en direct et en continu'
    ),
    (
        'https://www.bienpublic.com',
        'Le Bien Public',
        'Le Bien Public, l''actualité de Dijon et de la Côte d''Or (21)'
    ),
    (
        'https://www.20minutes.fr',
        '20 Minutes',
        '20 Minutes, information en continu. Actualités, Politique, Football, People, High Tech'
    );

INSERT INTO feed(title, url, source_id) VALUES
    (
        'A La Une',
        'https://www.franceinfo.fr/titres.rss',
        (SELECT id FROM source WHERE url = 'https://www.franceinfo.fr')
    ),
    (
        'A La Une',
        'https://www.lemonde.fr/rss/plus-lus.xml',
        (SELECT id FROM source WHERE url = 'https://www.lemonde.fr')
    ),
    (
        'A La Une',
        'https://www.liberation.fr/arc/outboundfeeds/rss-all/?outputType=xml',
        (SELECT id FROM source WHERE url = 'https://www.liberation.fr')
    ),
    (
        'A La Une',
        'https://www.lefigaro.fr/rss/figaro_actualites.xml',
        (SELECT id FROM source WHERE url = 'https://www.lefigaro.fr')
    ),
    (
        'A la Une',
        'https://www.leprogres.fr/rss',
        (SELECT id FROM source WHERE url = 'https://www.leprogres.fr')
    ),
    (
        'A La Une',
        'https://www.bfmtv.com/rss/news-24-7/',
        (SELECT id FROM source WHERE url = 'https://www.bfmtv.com')
    ),
    (
        'A La Une',
        'https://www.rfi.fr/fr/rss',
        (SELECT id FROM source WHERE url = 'https://www.rfi.fr')
    ),
    (
        'A La Une',
        'https://www.bienpublic.com/rss',
        (SELECT id FROM source WHERE url = 'https://www.bienpublic.com')
    ),
    (
        'A La Une',
        'https://www.20minutes.fr/feeds/rss-une.xml',
        (SELECT id FROM source WHERE url = 'https://www.20minutes.fr')
    ),
    (
        'A La Une',
        'https://www.lexpress.fr/arc/outboundfeeds/rss/alaune.xml',
        (SELECT id FROM source WHERE url = 'https://www.lexpress.fr')
    );
