#!/usr/bin/env bash

#Reload .env
set -a; source .env; set +a

docker compose exec mailserver setup email add donald@$FAKE_DOMAIN $EMAIL_PASSWORD
docker compose exec mailserver setup email add melanie@$FAKE_DOMAIN $EMAIL_PASSWORD
docker compose exec mailserver setup email list
