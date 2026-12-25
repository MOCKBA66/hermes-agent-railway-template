FROM nousresearch/hermes-agent:v0.23.3@sha256:3e9fe4c6ef36490f43aa0d0d80f9df64e9c92a576eee3042f1a97c8813c05355

COPY --chmod=0755 docker-entrypoint.sh /usr/local/bin/hermes-railway-entrypoint

# Normalize the entrypoint script: remove UTF-8 BOM and Windows line endings.
RUN python -c "from pathlib import Path; p=Path('/usr/local/bin/hermes-railway-entrypoint'); b=p.read_bytes(); b=b[3:] if b.startswith(bytes.fromhex('efbbbf')) else b; p.write_bytes(b.replace(bytes.fromhex('0d0a'), bytes.fromhex('0a')).replace(bytes.fromhex('0d'), bytes.fromhex('0a')))"

ENV HERMES_HOME=/data/.hermes \
    HERMES_WRITE_SAFE_ROOT=/data/.hermes \
    HERMES_LAZY_INSTALL_TARGET=/data/.hermes/lazy-packages \
    HERMES_DASHBOARD=1 \
    HERMES_DASHBOARD_HOST=0.0.0.0 \
    HERMES_GATEWAY_BOOTSTRAP_STATE=running

ENTRYPOINT ["/bin/sh", "/usr/local/bin/hermes-railway-entrypoint"]
CMD ["gateway", "run"]
