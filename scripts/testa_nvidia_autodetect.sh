#!/bin/bash
# Teste automático e seguro de backup dos pacotes NVIDIA
# Detecta pacotes instalados, gera .deb e testa restauração

PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
DATA=$(date '+%F_%H-%M-%S')
LOGFILE="/var/log/testa_nvidia_autodetect.log"
BACKUP_DIR="/tmp/nvidia_backup_auto_${DATA}"
RESTORE_DIR="/tmp/nvidia_restore_auto_${DATA}"

echo "==== INÍCIO DO TESTE AUTOMÁTICO NVIDIA - $DATA ====" | tee -a "$LOGFILE"

# Detectar todos os pacotes NVIDIA instalados
echo "[1/4] Detectando pacotes NVIDIA instalados..." | tee -a "$LOGFILE"
PACOTES=($(dpkg-query -W -f='${Package}\n' | grep -i nvidia))

if [[ ${#PACOTES[@]} -eq 0 ]]; then
    echo "❌ Nenhum pacote NVIDIA encontrado. Abortando." | tee -a "$LOGFILE"
    exit 1
fi

echo "✅ Pacotes detectados:" | tee -a "$LOGFILE"
for PKG in "${PACOTES[@]}"; do
    echo "  → $PKG" | tee -a "$LOGFILE"
done

# Etapa 2: gerar backups .deb
echo "[2/4] Gerando backups .deb..." | tee -a "$LOGFILE"
mkdir -p "$BACKUP_DIR"

for PKG in "${PACOTES[@]}"; do
    echo "  → Baixando pacote: $PKG" | tee -a "$LOGFILE"
    apt download "$PKG" -o=dir::cache="$BACKUP_DIR" >> "$LOGFILE" 2>&1
done

TOTAL_DEB=$(ls "$BACKUP_DIR"/*.deb 2>/dev/null | wc -l)
if [[ "$TOTAL_DEB" -eq 0 ]]; then
    echo "⚠️ Nenhum .deb gerado — talvez os pacotes não estejam nos repositórios atuais." | tee -a "$LOGFILE"
    exit 1
fi
echo "✅ $TOTAL_DEB arquivos .deb gerados em: $BACKUP_DIR" | tee -a "$LOGFILE"

# Etapa 3: testar cópia de restauração
echo "[3/4] Testando cópia de restauração..." | tee -a "$LOGFILE"
mkdir -p "$RESTORE_DIR"
cp "$BACKUP_DIR"/*.deb "$RESTORE_DIR"/
if [[ "$(ls "$RESTORE_DIR"/*.deb 2>/dev/null | wc -l)" -eq "$TOTAL_DEB" ]]; then
    echo "✅ Cópia simulada bem-sucedida em: $RESTORE_DIR" | tee -a "$LOGFILE"
else
    echo "❌ Falha ao copiar arquivos para teste de restauração." | tee -a "$LOGFILE"
fi

# Etapa 4: simulação das demais ações (sem execução real)
echo "[4/4] Simulando etapas subsequentes (sem executar nada real)..." | tee -a "$LOGFILE"
echo "  → sudo apt-mark unhold nvidia-*"
echo "  → sudo apt update"
echo "  → sudo apt install --only-upgrade 'nvidia-*' -y"
echo "  → sudo apt-mark hold nvidia-*"
echo "  → mv $BACKUP_DIR /tmp/nvidia_backup_<data>" | tee -a "$LOGFILE"

echo "==== TESTE AUTOMÁTICO CONCLUÍDO ====" | tee -a "$LOGFILE"
echo "📦 Backup:  $BACKUP_DIR"
echo "📦 Cópia:   $RESTORE_DIR"
echo "📄 Log:     $LOGFILE"
