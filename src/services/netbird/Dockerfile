ARG BASE_IMAGE=docker.io/netbirdio/netbird-server:0.79.0
FROM ${BASE_IMAGE}

COPY --chmod=0755 secret-entrypoint.sh /usr/local/bin/secret-entrypoint.sh
COPY --chmod=0755 netbird-entrypoint.sh /usr/local/bin/netbird-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/netbird-entrypoint.sh"]
CMD ["--config", "/etc/netbird/config.yaml"]
