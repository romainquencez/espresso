CREATE TABLE IF NOT EXISTS "user" (
    id UUID DEFAULT uuidv7() PRIMARY KEY,
    email VARCHAR(320) UNIQUE NOT NULL,
    name VARCHAR(250),
    picture VARCHAR(2000),
    provider VARCHAR(50) NOT NULL,
    provider_id VARCHAR(250) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now(),
    CONSTRAINT user_provider_unique UNIQUE (provider, provider_id)
);
