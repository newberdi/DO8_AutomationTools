DROP TABLE IF EXISTS users;

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    email TEXT NOT NULL UNIQUE
);

INSERT INTO users (name, email) VALUES
('Johny', 'Silverhand@samurai.local'),
('Morgan', 'Blackhand@militech.local'),
('Adam', 'Smasher@arasaka.local');