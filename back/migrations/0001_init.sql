CREATE TABLE IF NOT EXISTS source (
    id UUID DEFAULT uuidv7() PRIMARY KEY,
    url VARCHAR(2000),
    title VARCHAR(250),
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT 'now()',
    active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS feed (
    id UUID DEFAULT uuidv7() PRIMARY KEY,
    source_id  UUID NOT NULL,
    url VARCHAR(2000) NOT NULL UNIQUE,
    title VARCHAR(250),
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT 'now()',
    active BOOLEAN NOT NULL DEFAULT TRUE,
    FOREIGN KEY (source_id) REFERENCES source ("id") ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS item (
    id UUID DEFAULT uuidv7() PRIMARY KEY,
    feed_id UUID NOT NULL,
    permalink VARCHAR(2000) NOT NULL,
    title VARCHAR(250) NOT NULL,
    description TEXT,
    content TEXT,
    guid VARCHAR(250),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT 'now()',
    published_date TIMESTAMP WITH TIME ZONE,
    updated_date TIMESTAMP WITH TIME ZONE,
    search_vector tsvector GENERATED ALWAYS AS (
        setweight(to_tsvector('french', coalesce(title, '')), 'A') ||
        setweight(to_tsvector('french', coalesce(description, '')), 'B') ||
        setweight(to_tsvector('french', coalesce(content, '')), 'C')
    ) STORED,
    FOREIGN KEY (feed_id) REFERENCES feed ("id") ON DELETE CASCADE
);

CREATE INDEX idx_item_search_vector ON item USING GIN (search_vector);

CREATE TABLE IF NOT EXISTS enclosure (
    id UUID DEFAULT uuidv7() PRIMARY KEY,
    item_id UUID NOT NULL,
    description TEXT,
    credit VARCHAR(250),
    link VARCHAR(2000),
    width SMALLINT,
    height SMALLINT,
    FOREIGN KEY (item_id) REFERENCES item ("id") ON DELETE CASCADE
);

INSERT INTO source(url, title, description) VALUES
    (
        'https://www.lemonde.fr',
     'Le Monde',
     ' Actualités et Infos en France et dans le monde'
    );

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
);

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
