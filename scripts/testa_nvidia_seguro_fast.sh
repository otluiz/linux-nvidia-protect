#!/bin/bash
# Versão rápida do teste de backup seguro NVIDIA
# Baixa apenas alguns pacotes principais (.deb) e testa a cópia

PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
DATA=$(date '+%F_%H-%M-%S')
TEST_LOG="/var/log/testa_nvidia_seguro_fast.log"
BACKUP_DIR="/tmp/nvidia_backup_teste_fast_${DATA}"
RESTORE_DIR="/tmp/nvidia_restore_teste_fast_${DATA}"

echo "==== INÍCIO DO TESTE RÁPIDO NVIDIA - $DATA ====" | tee -a "$TEST_LOG"

# Etapa 1: criar diretório de backup
mkdir -p "$BACKUP_DIR"

# Lista curta de pacotes principais
PACOTES=("nvidia-driver" "nvidia-kernel-dkms" "libnvidia-gl-535" "nvidia-smi")

echo "[1/3] Baixando pacotes principais NVIDIA..." | tee -a "$TEST_LOG"
for PKG in "${PACOTES[@]}"; do
    echo "  → Baixando pacote: $PKG" | tee -a "$TEST_LOG"
    apt download "$PKG" -o=dir::cache="$BACKUP_DIR" >> "$TEST_LOG" 2>&1
done

# Verifica se os .deb foram baixados
TOTAL_DEB=$(ls "$BACKUP_DIR"/*.deb 2>/dev/null | wc -l)
if [[ "$TOTAL_DEB" -eq 0 ]]; then
    echo "⚠️ Nenhum .deb gerado. Verifique se os pacotes existem no sistema." | tee -a "$TEST_LOG"
    exit 1
else
    echo "✅ $TOTAL_DEB arquivos .deb gerados em: $BACKUP_DIR" | tee -a "$TEST_LOG"
fi

# Etapa 2: Testar restauração (apenas cópia)
echo "[2/3] Testando cópia de restauração..." | tee -a "$TEST_LOG"
mkdir -p "$RESTORE_DIR"
cp "$BACKUP_DIR"/*.deb "$RESTORE_DIR"/
if [[ "$(ls "$RESTORE_DIR"/*.deb 2>/dev/null | wc -l)" -eq "$TOTAL_DEB" ]]; then
    echo "✅ Cópia simulada bem-sucedida em: $RESTORE_DIR" | tee -a "$TEST_LOG"
else
    echo "❌ Falha na cópia de teste." | tee -a "$TEST_LOG"
fi

# Etapa 3: Simulação (sem executar nada real)
echo "[3/3] Simulando etapas de atualização (sem executar)..." | tee -a "$TEST_LOG"
echo "  → sudo apt-mark unhold nvidia-driver nvidia-kernel-dkms" | tee -a "$TEST_LOG"
echo "  → sudo apt update" | tee -a "$TEST_LOG"
echo "  → sudo apt install --only-upgrade 'nvidia-*' -y" | tee -a "$TEST_LOG"
echo "  → sudo apt-mark hold nvidia-driver nvidia-kernel-dkms" | tee -a "$TEST_LOG"

echo "==== TESTE RÁPIDO CONCLUÍDO ====" | tee -a "$TEST_LOG"
echo "📦 Backup: $BACKUP_DIR"
echo "📦 Cópia:  $RESTORE_DIR"
echo "📄 Log:    $TEST_LOG"
