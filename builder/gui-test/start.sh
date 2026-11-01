#!/bin/bash
A=$(ls ~/orca-builder/out/wip/81587716-wip/*.AppImage | head -1)
docker rm -f orca-gui >/dev/null 2>&1
docker run -d --name orca-gui --network host --cpus=6 --cpu-shares=256 --memory=8g -v ~/orca-builder/test-dd:/dd -v "$A":/app.AppImage:ro -v ~/orca-builder/gui-test/shots:/shots -e DISPLAY=:7 -e LIBGL_ALWAYS_SOFTWARE=1 -e WEBKIT_DISABLE_COMPOSITING_MODE=1 -e WEBKIT_DISABLE_DMABUF_RENDERER=1 -e SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt -e LANG=en_US.UTF-8 orca-gui-test sleep 7200 >/dev/null
docker exec -u root orca-gui sh -c "apt-get install -y -qq --no-install-recommends locales >/dev/null 2>&1; sed -i \"s/# en_US.UTF-8/en_US.UTF-8/\" /etc/locale.gen; locale-gen >/dev/null 2>&1"
docker exec -d orca-gui sh -c "Xvfb :7 -screen 0 1700x1000x24 +extension GLX +render -noreset > /tmp/x.log 2>&1"
sleep 2; docker exec -d orca-gui sh -c "dbus-launch --exit-with-session openbox > /tmp/wm.log 2>&1"
sleep 1; docker exec -d orca-gui sh -c "cd /tmp && /app.AppImage --appimage-extract-and-run --datadir /dd > /tmp/orca.log 2>&1"
