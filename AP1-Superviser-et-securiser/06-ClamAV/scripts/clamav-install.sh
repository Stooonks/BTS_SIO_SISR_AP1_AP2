#!/bin/bash
# ClamAV sur un serveur Linux RedOne, sur le modèle de SRV-SUPERVISION :
# démon temps réel + mises à jour freshclam + scan hebdomadaire, journaux lus par Wazuh
set -e
export DEBIAN_FRONTEND=noninteractive
echo "== $(hostname)"
apt-get -qq update
apt-get -qq install -y clamav clamav-daemon clamav-freshclam >/dev/null
systemctl stop clamav-freshclam
freshclam --quiet || true          # première base de signatures
systemctl enable --now clamav-freshclam clamav-daemon >/dev/null 2>&1
mkdir -p /var/quarantine && chmod 700 /var/quarantine
cat > /etc/cron.d/clamav-scan-hebdo <<'EOF'
# Scan antivirus hebdomadaire (dimanche 2 h) - infectés déplacés en quarantaine
0 2 * * 0 root /usr/bin/clamscan --recursive --infected --move=/var/quarantine --exclude-dir=^/var/quarantine --log=/var/log/clamav/scan-hebdo.log /home /tmp /var/www /srv 2>/dev/null
EOF
# Journaux ClamAV envoyés à Wazuh (si l'agent est présent)
if [ -f /var/ossec/etc/ossec.conf ] && ! grep -q '/var/log/clamav/clamav.log' /var/ossec/etc/ossec.conf; then
  sed -i 's#</ossec_config>#  <localfile>\n    <log_format>syslog</log_format>\n    <location>/var/log/clamav/clamav.log</location>\n  </localfile>\n  <localfile>\n    <log_format>syslog</log_format>\n    <location>/var/log/clamav/scan-hebdo.log</location>\n  </localfile>\n</ossec_config>#' /var/ossec/etc/ossec.conf
  systemctl restart wazuh-agent 2>/dev/null || true
fi
sleep 20
echo "clamav-daemon=$(systemctl is-active clamav-daemon) freshclam=$(systemctl is-active clamav-freshclam) signatures=$(ls /var/lib/clamav/*.c?d 2>/dev/null | wc -l) RAM_dispo=$(free -m | awk 'NR==2{print $7}')Mo"
