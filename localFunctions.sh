#!/bin/bash

export DOCKER_PATH=./docker
export SERVER_COMPOSE_FILE_PATH=$DOCKER_PATH/docker-compose.yml
#SERVER_COMPOSE_FILE_PATH=$DOCKER_PATH/docker-compose.test.yml

if [ -f $DOCKER_PATH/.env ]; then
    set -a
    source $DOCKER_PATH/.env
    set +a
fi

ENV_DIRS=(/ /nginx /php-fpm /php-cli /mysql /mailhog /minio)

# https://docs.docker.com/compose/environment-variables/envvars/#compose_env_files
export COMPOSE_PROJECT_NAME=smart-shop-crm
# export COMPOSE_FILE=$DOCKER_PATH/docker-compose.yml
# export COMPOSE_FILE=$COMPOSE_FILE
# export COMPOSE_ENV_FILES=$COMPOSE_ENV_FILES

function makeCopyFromEnvFile()
{
    COPY_FROM_ENV=".env"

    if [[ -n "$1" ]]; then
        COPY_FROM_ENV+=".$1"
    else
        COPY_FROM_ENV+=".example"
    fi
}

# Create .env from .env.example
function env()
{
    makeCopyFromEnvFile "$1"

    # if [ ! -f .env ]; then
        cp ./$COPY_FROM_ENV ./.env
    # fi
}

function dockerEnv()
{
    makeCopyFromEnvFile "$1"

    for dir in ${ENV_DIRS[@]} ; do
        cp ./$DOCKER_PATH/$dir/$COPY_FROM_ENV ./$DOCKER_PATH/$dir/.env
    done

    # if [ ! -f $DOCKER_PATH/.env ]; then
    #     cp $DOCKER_PATH/$COPY_FROM_ENV $DOCKER_PATH/.env
    # fi
}

function status()
{
    docker compose ps
}

function start()
{
    docker compose up -d --force-recreate --remove-orphans
    status
}

function start-production-dependents()
{
    export COMPOSE_PATH_SEPARATOR=:
    export COMPOSE_FILE=$DOCKER_PATH/docker-compose.production.yml:$DOCKER_PATH/docker-compose.production.dependencies.yml
    docker compose up -d --force-recreate --remove-orphans
    status
}

function stop()
{
    docker compose down --remove-orphans
}

function restart()
{
    docker compose restart "${@:1}"
}

function pull()
{
    docker compose pull --no-parallel
}

function build()
{
	docker compose build "${@:1}"
}

function bash()
{
    CONTAINER="${1:-php-cli}";
    echo $CONTAINER;

    docker compose run --rm $CONTAINER bash
}

function test()
{
    docker compose run --rm php-cli bash -c "./vendor/bin/phpunit --colors=always ${@:1}"
}

function sh()
{
    CONTAINER="${1:-php-cli}";

    docker compose run --rm $CONTAINER sh
}

function artisan()
{
    docker compose run --rm php-cli bash -c "php artisan ${@:1}"
}

function composer()
{
    docker compose run --rm php-cli bash -c "composer ${@:1}"
}

function logs()
{
    docker compose logs "${@:1}"
}

function create-context()
{
    MODULE_NAME=${@:1}
    CONTEXT_NAME=${@:2}

    echo $MODULE_NAME;
    MODULE_NAMEN=$MODULE_NAME | grep -o '*()'
    echo $MODULE_NAMEN $CONTEXT_NAME;

    # mkdir -p "$PWD/src/Domains/$MODULE_NAME/$CONTEXT_NAME/{Application/$CONTEXT_NAME/Queries,Application/$CONTEXT_NAME/Commands,Domian/$CONTEXT_NAME/Services/Contracts,Infrastructure/$CONTEXT_NAME/Repositories/Doctrine,Presentation/Http/API/REST/Controllers}"
}

function nginx-restart()
{
    docker compose exec nginx bash -c "nginx -t && nginx -s reload && service nginx restart"
}

function generateSwaggerDocs()
{
    echo "Generating Client OpenAPI docs"
    $PWD/vendor/bin/openapi $PWD/app/Http/Controllers $PWD/Modules -o $PWD/docs/doc.yaml --version 3.1.0
}

function cc()
{
    docker compose run --rm php-cli bash -c "php artisan config:clear"
    docker compose run --rm php-cli bash -c "php artisan cache:clear"
    docker compose run --rm php-cli bash -c "php artisan event:clear"
    docker compose run --rm php-cli bash -c "php artisan route:clear"
    docker compose run --rm php-cli bash -c "php artisan view:clear"
}

function linter()
{
    ./vendor/bin/pint --config ./pint.json "${@:1}"
}
