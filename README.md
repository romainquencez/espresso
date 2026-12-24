# Espresso

## Installation

```shell
cp back/.env.example back/.env
cp front/.env.example front/.env
docker compose up -d
```

http://localhost:5173

## Jouer les migrations

```shell
docker compose run --rm back npm run migrate
```

## Mettre à jour les flux

```shell
 docker compose run --rm back npm run refresh
```

## Nouvel index

Lancer avec :

```shell
python3 -m http.server 8080
```
