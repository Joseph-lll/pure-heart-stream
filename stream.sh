#!/bin/bash
set -e

STREAM_KEY="${STREAM_KEY:-wkbx-pz6a-vug7-y8ue-cajy}"
RTMP_URL="rtmp://a.rtmp.youtube.com/live2/${STREAM_KEY}"

echo "=== Pure Heart 靜心 24/7 Stream ==="
echo "Time: $(date)"

mkdir -p /tmp/videos

download_gdrive() {
  local file_id="$1"
  local output="$2"
  if [ ! -f "$output" ] || [ ! -s "$output" ]; then
    echo "Downloading: $output from Google Drive..."
    gdown "https://drive.google.com/uc?id=${file_id}" -O "$output" --fuzzy
    echo "Done: $(du -sh $output | cut -f1)"
  else
    echo "Already cached: $output ($(du -sh $output | cut -f1))"
  fi
}

# Google Drive File IDs (set via environment variables)
download_gdrive "${GDRIVE_ID1}" /tmp/videos/v1.mp4
download_gdrive "${GDRIVE_ID2}" /tmp/videos/v2.mp4
download_gdrive "${GDRIVE_ID3}" /tmp/videos/v3.mp4
download_gdrive "${GDRIVE_ID4}" /tmp/videos/v4.mp4

# Build playlist
cat > /tmp/playlist.txt << PLAYLIST
file '/tmp/videos/v1.mp4'
file '/tmp/videos/v2.mp4'
file '/tmp/videos/v3.mp4'
file '/tmp/videos/v4.mp4'
PLAYLIST

echo "All videos ready. Starting stream to YouTube..."

while true; do
  echo "[$(date)] FFmpeg starting..."
  ffmpeg \
    -re -stream_loop -1 \
    -f concat -safe 0 -i /tmp/playlist.txt \
    -vf "scale=1280:720" \
    -c:v libx264 -preset ultrafast \
    -b:v 1500k -maxrate 2000k -bufsize 4000k \
    -g 60 -keyint_min 60 \
    -c:a aac -b:a 128k -ar 44100 \
    -f flv "$RTMP_URL" || true

  echo "[$(date)] FFmpeg stopped, restarting in 5s..."
  sleep 5
done
