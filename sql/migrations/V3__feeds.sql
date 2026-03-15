ALTER TABLE item ALTER COLUMN guid TYPE VARCHAR(2000);

INSERT INTO feed(feed_url) VALUES
    ('https://www.lesoir.be/rss/2/cible_principale'),
    ('http://feeds.feedburner.com/actu/dDcd'),
    ('https://www.bfmtv.com/rss/news-24-7/'),
    ('https://www.cnews.fr/rss.xml'),
    ('https://www.france24.com/fr/rss'),
    ('https://www.la-croix.com/feeds/rss/site.xml'),
    ('https://www.blogdumoderateur.com/feed/');