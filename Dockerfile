FROM node:22-bookworm-slim

# Vulkan CPU driver (mesa lavapipe) lets the Real-ESRGAN binary run without a GPU.
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl unzip libvulkan1 mesa-vulkan-drivers \
 && rm -rf /var/lib/apt/lists/*

# Free AI upscaler: Real-ESRGAN ncnn build (open source, no API key).
ARG REALESRGAN_RELEASE=v0.2.5.0
ARG REALESRGAN_ZIP=realesrgan-ncnn-vulkan-20220424-ubuntu.zip
RUN curl -fL -o /tmp/realesrgan.zip "https://github.com/xinntao/Real-ESRGAN/releases/download/${REALESRGAN_RELEASE}/${REALESRGAN_ZIP}" \
 && mkdir -p /opt/realesrgan \
 && unzip -q /tmp/realesrgan.zip -d /tmp/realesrgan-extract \
 && mv /tmp/realesrgan-extract/*/* /opt/realesrgan/ \
 && chmod +x /opt/realesrgan/realesrgan-ncnn-vulkan \
 && rm -rf /tmp/realesrgan.zip /tmp/realesrgan-extract

WORKDIR /app
COPY package*.json ./
RUN npm install --omit=dev
COPY . .

CMD ["npm", "start"]
