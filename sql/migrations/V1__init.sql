CREATE TABLE IF NOT EXISTS feed (
    id UUID PRIMARY KEY DEFAULT (gen_random_UUID()),
    feed_url VARCHAR(2000) NOT NULL UNIQUE,
    site_url VARCHAR(2000),
    title VARCHAR(250),
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT 'now()',
    active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS item (
    id UUID PRIMARY KEY DEFAULT (gen_random_UUID()),
    feed_id UUID NOT NULL,
    permalink VARCHAR(2000) NOT NULL,
    title VARCHAR(250) NOT NULL,
    description TEXT,
    content TEXT,
    guid VARCHAR(250),
    copyright VARCHAR(250),
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT 'now()',
    published_date TIMESTAMP WITH TIME ZONE,
    updated_date TIMESTAMP WITH TIME ZONE,
    FOREIGN KEY (feed_id) REFERENCES feed ("id") ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS enclosure (
    id UUID PRIMARY KEY DEFAULT (gen_random_UUID()),
    item_id UUID NOT NULL,
    description TEXT,
    credit VARCHAR(250),
    link VARCHAR(2000),
    width SMALLINT,
    height SMALLINT,
    FOREIGN KEY (item_id) REFERENCES item ("id") ON DELETE CASCADE
);

INSERT INTO feed(feed_url) VALUES
    ('https://www.lemonde.fr/rss/une.xml'),
    ('https://www.lepoint.fr/arc/outboundfeeds/rss/category/monde/'),
    ('https://rss.nytimes.com/services/xml/rss/nyt/HomePage.xml'),
    ('https://www.frandroid.com/feed');