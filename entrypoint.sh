#!/bin/bash

USER_NAME="${SSH_USER:-ddfathu}"
USER_PASS="${SSH_PASSWORD:-123456}"
MAIN_PORT="${PORT:-8080}"

echo "[*] Mengonfigurasi User SSH..."
if ! id "$USER_NAME" &>/dev/null; then
    useradd -m -s /bin/bash "$USER_NAME"
    usermod -aG sudo "$USER_NAME"
fi
echo "$USER_NAME:$USER_PASS" | chpasswd

# --- PRO SETTING: COLORFUL BANNER DENGAN ATURAN ---
# Kode warna ANSI
RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
NC='\033[0m' # No Color (Reset)

cat <<EOF > /etc/ssh/banner
${GREEN}*****************************************************${NC}
${BLUE}        SELAMAT DATANG DI SERVER RAILWAY            ${NC}
${YELLOW}        Owner   : @kopikapal1                       ${NC}
${YELLOW}        Channel : @https://t.me/CFVPN_Kuncung        ${NC}
${GREEN}*****************************************************${NC}
${RED}          WARNING: PERATURAN SERVER                 ${NC}
${RED}*****************************************************${NC}
${YELLOW}DILARANG KERAS:
- Melakukan DDOS / Attack / Hacking
- Melakukan Mining Crypto
- Melakukan Spam / Fraud
- Menyebarkan konten ilegal
${RED}Pelanggaran = BANNED PERMANEN TANPA PENGEMBALIAN${NC}
${GREEN}*****************************************************${NC}
EOF

# Update konfigurasi sshd
sed -i 's/^#Banner none/Banner \/etc\/ssh\/banner/' /etc/ssh/sshd_config
sed -i 's/^Banner.*/Banner \/etc\/ssh\/banner/' /etc/ssh/sshd_config
sed -i 's/^PrintMotd .*/PrintMotd yes/' /etc/ssh/sshd_config

grep -q "Banner /etc/ssh/banner" /etc/ssh/sshd_config || echo "Banner /etc/ssh/banner" >> /etc/ssh/sshd_config
grep -q "PrintMotd yes" /etc/ssh/sshd_config || echo "PrintMotd yes" >> /etc/ssh/sshd_config
# ---------------------------------------------------

echo "[*] Memulai OpenSSH Server di Port 22..."
/usr/sbin/sshd

echo "[*] Membuat konfigurasi Stunnel tunggal di Port $MAIN_PORT..."
cat <<EOF > /etc/stunnel/stunnel.conf
pid = /var/run/stunnel.pid
foreground = yes
debug = 4

[ssh-ssl]
accept = 0.0.0.0:$MAIN_PORT
connect = 127.0.0.1:22
cert = /etc/stunnel/stunnel.pem
EOF

echo "[*] Memulai Stunnel..."
exec stunnel /etc/stunnel/stunnel.conf
