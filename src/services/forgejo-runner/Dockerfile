ARG BASE_IMAGE=data.forgejo.org/forgejo/runner:13
FROM ${BASE_IMAGE}

COPY --chmod=0755 secret-entrypoint.sh /usr/local/bin/secret-entrypoint.sh
COPY --chmod=0755 register-entrypoint.sh /usr/local/bin/register-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/secret-entrypoint.sh", "/usr/local/bin/register-entrypoint.sh"]
CMD ["/usr/bin/dumb-init", "/bin/forgejo-runner", "daemon", "--config", "/etc/forgejo-runner/config.yml"]
