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
    title TEXT NOT NULL,
    description TEXT,
    content TEXT,
    guid TEXT,
    copyright TEXT,
    image TEXT,
    image_source TEXT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT 'now()',
    published_date TIMESTAMP WITH TIME ZONE,
    updated_date TIMESTAMP WITH TIME ZONE,
    search_vector tsvector GENERATED ALWAYS AS (
        setweight(to_tsvector('french', coalesce(title, '')), 'A') ||
        setweight(to_tsvector('french', coalesce(description, '')), 'B') ||
        setweight(to_tsvector('french', coalesce(content, '')), 'C')
    ) STORED,
    FOREIGN KEY (feed_id) REFERENCES feed ("id") ON DELETE CASCADE,
    CONSTRAINT item_feed_guid_unique UNIQUE (feed_id, guid)
);

CREATE INDEX idx_item_search_vector ON item USING GIN (search_vector);

INSERT INTO source(url, title, description) VALUES
    (
        'https://www.lemonde.fr',
     'Le Monde',
     ' Actualités et Infos en France et dans le monde'
    );

INSERT INTO feed(title, url, source_id) VALUES
(
    'A la une',
    'https://www.lemonde.fr/rss/unehttp://localhost:8000.xml',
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
