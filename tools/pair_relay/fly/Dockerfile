# B2B VESPER TV's own relay (pairing, Transfer, Sync, Play on TV, Remote
# assistance, AI apps) on Fly.io. Build context: the repository root.
FROM python:3.12-slim
WORKDIR /app
COPY tools/pair_relay/*.py tools/pair_relay/*.html /app/
COPY assets/pair/pair.html /app/pair.html
ENV PAIR_HOST=0.0.0.0 \
    PAIR_PORT=8080 \
    PAIR_PAGE=/app/pair.html \
    PAIR_SYNC_PAGE=/app/sync.html \
    PAIR_ASSIST_PAGE=/app/assist.html \
    PAIR_VAULT_DIR=/data/vault \
    PYTHONUNBUFFERED=1
EXPOSE 8080
CMD ["python", "/app/relay.py"]
