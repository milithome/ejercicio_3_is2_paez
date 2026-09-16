#!/bin/bash

set -e

docker compose up -d
docker compose exec webapp bundle install
docker compose exec webapp bundle exec rake db:migrate
docker compose exec webapp /bin/bash
