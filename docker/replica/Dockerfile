FROM postgres:17.7-alpine

RUN apk add --no-cache postgresql-pg_cron && \
    cp /usr/lib/postgresql17/pg_cron.so /usr/local/lib/postgresql/ && \
    cp /usr/share/postgresql17/extension/* /usr/local/share/postgresql/extension

COPY scripts/01-init-replica.sh /docker-entrypoint-initdb.d/01-init-replica.sh

RUN chmod +x /docker-entrypoint-initdb.d/*.sh
