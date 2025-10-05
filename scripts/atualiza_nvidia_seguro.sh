#!/bin/bash
# Atualiza os drivers NVIDIA de forma segura
## sudo /usr/local/bin/atualiza_nvidia_seguro.sh
##Log e controle
## Log de verificação: /var/log/verifica_nvidia.log
## Log de atualização: /var/log/atualiza_nvidia.log

PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
LOGFILE="/var/log/atualiza_nvidia.log"
EMAIL="otluiz@gmail.com"
DATA=$(date '+%F %T')

echo "$DATA - Iniciando atualização segura NVIDIA" >> "$LOGFILE"

# Remover o hold
sudo apt-mark unhold nvidia-driver nvidia-kernel-dkms >> "$LOGFILE" 2>&1

# Atualizar apenas pacotes NVIDIA
sudo apt update >> "$LOGFILE" 2>&1
sudo apt install --only-upgrade 'nvidia-*' -y >> "$LOGFILE" 2>&1

# Voltar o hold
sudo apt-mark hold nvidia-driver nvidia-kernel-dkms >> "$LOGFILE" 2>&1

# Enviar notificação por e-mail
printf "✅ Atualização segura NVIDIA concluída em %s.\nVerifique o log em %s para detalhes." \
"$DATA" "$LOGFILE" | mail -s "Atualização NVIDIA Concluída" "$EMAIL"

echo "$DATA - Atualização concluída e hold reaplicado." >> "$LOGFILE"
