FROM python:3.11-slim

RUN apt-get update && apt-get install -y \
    ffmpeg \
    curl \
    && pip install gdown \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY stream.sh .
RUN chmod +x stream.sh

CMD ["/app/stream.sh"]
