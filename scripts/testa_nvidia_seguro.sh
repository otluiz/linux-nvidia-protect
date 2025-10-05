#!/bin/bash
# Testa a rotina de atualização segura da NVIDIA sem modificar o sistema

PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
DATA=$(date '+%F_%H-%M-%S')
TEST_LOG="/var/log/testa_nvidia_seguro.log"
BACKUP_DIR="/tmp/nvidia_backup_teste_${DATA}"
RESTORE_DIR="/tmp/nvidia_restore_teste_${DATA}"

echo "==== INÍCIO DO TESTE SEGURO NVIDIA - $DATA ====" | tee -a "$TEST_LOG"

# Etapa 1: Geração de backup .deb dos pacotes instalados
echo "[1/3] Gerando backups .deb dos pacotes NVIDIA..." | tee -a "$TEST_LOG"
mkdir -p "$BACKUP_DIR"

dpkg -l | awk '/nvidia/ {print $2}' | while read -r PKG; do
    echo "  → Tentando baixar pacote: $PKG" | tee -a "$TEST_LOG"
    apt download "$PKG" -o=dir::cache="$BACKUP_DIR" >> "$TEST_LOG" 2>&1
done

TOTAL_DEB=$(ls "$BACKUP_DIR"/*.deb 2>/dev/null | wc -l)
if [[ "$TOTAL_DEB" -eq 0 ]]; then
    echo "⚠️ Nenhum arquivo .deb foi gerado. Verifique nomes de pacotes NVIDIA instalados." | tee -a "$TEST_LOG"
    exit 1
else
    echo "✅ $TOTAL_DEB arquivos .deb gerados com sucesso em: $BACKUP_DIR" | tee -a "$TEST_LOG"
fi

# Etapa 2: Teste de restauração (sem reinstalar)
echo "[2/3] Testando cópia de restauração..." | tee -a "$TEST_LOG"
mkdir -p "$RESTORE_DIR"
cp "$BACKUP_DIR"/*.deb "$RESTORE_DIR"/

if [[ "$(ls "$RESTORE_DIR"/*.deb 2>/dev/null | wc -l)" -eq "$TOTAL_DEB" ]]; then
    echo "✅ Cópia de restauração simulada com sucesso para: $RESTORE_DIR" | tee -a "$TEST_LOG"
else
    echo "❌ Falha ao copiar pacotes para teste de restauração." | tee -a "$TEST_LOG"
fi

# Etapa 3: Simulação das demais fases
echo "[3/3] Simulando etapas posteriores (sem execução real)..." | tee -a "$TEST_LOG"
echo "  → sudo apt-mark unhold nvidia-driver nvidia-kernel-dkms" | tee -a "$TEST_LOG"
echo "  → sudo apt update" | tee -a "$TEST_LOG"
echo "  → sudo apt install --only-upgrade 'nvidia-*' -y" | tee -a "$TEST_LOG"
echo "  → sudo apt-mark hold nvidia-driver nvidia-kernel-dkms" | tee -a "$TEST_LOG"
echo "  → mv $BACKUP_DIR /tmp/nvidia_backup_<data>" | tee -a "$TEST_LOG"

echo "==== TESTE CONCLUÍDO COM SUCESSO ====" | tee -a "$TEST_LOG"
echo "📦 Arquivos gerados:"
echo "  Backup .deb: $BACKUP_DIR"
echo "  Cópia de restauração: $RESTORE_DIR"
echo "📄 Log completo: $TEST_LOG"
