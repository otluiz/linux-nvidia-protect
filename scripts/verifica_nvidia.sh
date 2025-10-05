#!/bin/bash
# Verifica se há atualizações NVIDIA e envia e-mail

PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
LOGFILE="/var/log/verifica_nvidia.log"
EMAIL="otluiz@gmail.com"

ATUALIZACOES_NVIDIA=$(apt list --upgradable 2>/dev/null | grep -E "^nvidia-.*/.*\[upgradable" | cut -d'/' -f1)

if [[ -n "$ATUALIZACOES_NVIDIA" ]]; then
    printf "⚠️ Atualizações NVIDIA disponíveis:\n\n%s\n\nPara atualizar com segurança, rode o comando:\n  sudo /usr/local/bin/atualiza_nvidia_seguro.sh\n" \
    "$ATUALIZACOES_NVIDIA" | mail -s "Atualizações NVIDIA Detectadas" "$EMAIL"
    echo "$(date '+%F %T') - Atualizações encontradas." >> "$LOGFILE"
else
    printf "Nenhuma atualização nova para drivers NVIDIA foi encontrada.\n" \
    | mail -s "Verificação NVIDIA - Sem Novidades" "$EMAIL"
    echo "$(date '+%F %T') - Nenhuma atualização." >> "$LOGFILE"
fi
