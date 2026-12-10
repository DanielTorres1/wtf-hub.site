#!/bin/bash

# Validación de usuario root
if [ "$(id -u)" != "0" ]; then
    echo "Este script sólo puede ser ejecutado por el usuario root."
    exit 1
fi

apt update

mkdir -p /usr/share/lanscanner/  2>/dev/null

SOURCE_LINE="deb http://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware"
SOURCE_FILE="/etc/apt/sources.list"

# Check if the line is already present
if ! grep -Fxq "$SOURCE_LINE" "$SOURCE_FILE"; then
    echo "$SOURCE_LINE" | sudo tee -a "$SOURCE_FILE" > /dev/null
    echo "Line added to sources.list."
else
    echo "Line already present in sources.list."
fi


rm -rf source 2>/dev/null
mkdir source
cd source
rm /etc/apt/keyrings/docker.gpg 2>/dev/null

sudo apt install -y openssl libssl-dev git

git clone https://DanielTorres1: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@github.com/DanielTorres1/lanscanner.git
cd lanscanner
bash instalar.sh
cd ..


git clone https://DanielTorres1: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@github.com/DanielTorres1/webgo.git
cd webgo
bash instalar.sh
cd ..

git clone https://DanielTorres1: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@github.com/DanielTorres1/Webtester.git
cd Webtester
bash instalar.sh
cd ..


git clone https://DanielTorres1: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@github.com/DanielTorres1/PassSuite.git
cd PassSuite
bash instalar.sh
cd ..

git clone https://DanielTorres1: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@github.com/DanielTorres1/ADtester.git
cd ADtester
bash instalar.sh
cd ..

# ─── Configuración de shareuser y túnel SSH (/home/shareuser/tunnel.sh) ───
echo "Configurando usuario shareuser, SSH (puerto 2222) y dependencias de tunnel.sh..."

apt install -y openssh-server openssh-client netcat-openbsd sudo

# Configurar sshd en puerto 2222
SSHD_CONFIG="/etc/ssh/sshd_config"
if grep -Eq '^Port[[:space:]]+' "$SSHD_CONFIG"; then
    sed -i -E 's/^Port[[:space:]]+.*/Port 2222/' "$SSHD_CONFIG"
elif grep -Eq '^#Port[[:space:]]+' "$SSHD_CONFIG"; then
    sed -i -E '0,/^#Port[[:space:]]+.*/s//Port 2222/' "$SSHD_CONFIG"
else
    echo "Port 2222" >> "$SSHD_CONFIG"
fi

if grep -Eq '^PubkeyAuthentication[[:space:]]+' "$SSHD_CONFIG"; then
    sed -i -E 's/^PubkeyAuthentication[[:space:]]+.*/PubkeyAuthentication yes/' "$SSHD_CONFIG"
elif grep -Eq '^#PubkeyAuthentication[[:space:]]+' "$SSHD_CONFIG"; then
    sed -i -E '0,/^#PubkeyAuthentication[[:space:]]+.*/s//PubkeyAuthentication yes/' "$SSHD_CONFIG"
else
    echo "PubkeyAuthentication yes" >> "$SSHD_CONFIG"
fi

mkdir -p /run/sshd
sshd -t
systemctl enable --now ssh
systemctl restart ssh

# Crear usuario local shareuser, asignar password y otorgar sudo sin contraseña
if ! id shareuser >/dev/null 2>&1; then
    useradd -m -s /bin/bash shareuser
fi
echo 'shareuser:kali' | chpasswd
usermod -aG sudo shareuser

cat <<'EOF' > /etc/sudoers.d/shareuser
shareuser ALL=(ALL:ALL) NOPASSWD: ALL
EOF
chmod 0440 /etc/sudoers.d/shareuser
visudo -cf /etc/sudoers.d/shareuser

# Configurar directorio .ssh y llave privada embebida para shareuser
install -d -m 700 -o shareuser -g shareuser /home/shareuser/.ssh
cat <<'EOF' > /home/shareuser/.ssh/shareuser.id_rsa
-----BEGIN OPENSSH PRIVATE KEY-----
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
-----END OPENSSH PRIVATE KEY-----
EOF
chown shareuser:shareuser /home/shareuser/.ssh/shareuser.id_rsa
chmod 0600 /home/shareuser/.ssh/shareuser.id_rsa

if [ ! -f /home/shareuser/.ssh/authorized_keys ]; then
    install -m 600 -o shareuser -g shareuser /dev/null /home/shareuser/.ssh/authorized_keys
fi

# Instalar tunnel.sh para ejecución manual como shareuser
cat <<'EOF' > /home/shareuser/tunnel.sh
#!/bin/bash
# tunnel.sh — Túnel SSH reverso persistente con auto-reconexión

# ─── Configuración ───────────────────────────────────────────
VPS_IP="185.2.103.118"
VPS_USER="shareuser"
SSH_KEY="/home/shareuser/.ssh/shareuser.id_rsa"

DEST_IP="localhost"
DEST_PORT="2222"                    # Puerto SSH del destino local
TUNNEL_PORT="2223"              # Puerto que se abrirá en el VPS (cambiado, 2222 ocupado)

RETRY_DELAY=5                   # Segundos entre reintentos
# ─────────────────────────────────────────────────────────────

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

check_dest() {
    nc -z -w 4 "$DEST_IP" "$DEST_PORT" 2>/dev/null
}

log "Iniciando túnel SSH: ${VPS_USER}@${VPS_IP} → túnel a ${DEST_IP}:${DEST_PORT} en puerto remoto ${TUNNEL_PORT}"

while true; do

    # Verificar que el destino local es accesible antes de abrir el túnel
    if ! check_dest; then
        log "⚠️  ${DEST_IP}:${DEST_PORT} no responde. ¿SSH activo en esa máquina? Reintentando en ${RETRY_DELAY}s..."
        sleep "$RETRY_DELAY"
        continue
    fi

    log "✅ ${DEST_IP}:${DEST_PORT} OK. Abriendo túnel..."

    ssh -i "$SSH_KEY" \
        -o ServerAliveInterval=15 \
        -o ServerAliveCountMax=3 \
        -o ExitOnForwardFailure=yes \
        -o StrictHostKeyChecking=no \
        -o ConnectTimeout=10 \
        -N -R "${TUNNEL_PORT}:${DEST_IP}:${DEST_PORT}" \
        "${VPS_USER}@${VPS_IP}"

    EXIT_CODE=$?
    log "⛔ Túnel cerrado (código: ${EXIT_CODE}). Reconectando en ${RETRY_DELAY}s..."
    sleep "$RETRY_DELAY"

done
EOF
chown shareuser:shareuser /home/shareuser/tunnel.sh
chmod 0750 /home/shareuser/tunnel.sh
