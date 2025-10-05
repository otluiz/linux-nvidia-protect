#!/bin/bash
# Backup seguro e validado dos pacotes NVIDIA
# Autor: otluiz @ quantumSystem

PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
DATA=$(date '+%F_%H-%M-%S')
LOGFILE="/var/log/backup_nvidia_seguro.log"
BACKUP_DIR="/tmp/nvidia_backup_${DATA}"
RESTORE_DIR="/tmp/nvidia_restore_${DATA}"
HOME_DIR="/home/otluiz"

echo "==== INÍCIO DO BACKUP SEGURO NVIDIA - $DATA ====" | tee -a "$LOGFILE"

# 1️⃣ Verifica se nvidia-smi está disponível
if ! command -v nvidia-smi &>/dev/null; then
    echo "❌ nvidia-smi não encontrado. O driver pode não estar instalado corretamente." | tee -a "$LOGFILE"
    exit 1
fi

# 2️⃣ Captura versão do driver e número principal
DRIVER_VERSION=$(nvidia-smi --query-gpu=driver_version --format=csv,noheader | head -n1)
DRIVER_MAJOR=$(echo "$DRIVER_VERSION" | cut -d'.' -f1)

echo "🔍 Versão ativa do driver: $DRIVER_VERSION" | tee -a "$LOGFILE"

# 3️⃣ Detecta tipo do driver (open ou proprietário)
if dpkg-query -W -f='${Package}\n' | grep -q '^nvidia-open-'; then
    DRIVER_TYPE="open"
else
    DRIVER_TYPE="driver"
fi

PKG_EXPECT="nvidia-${DRIVER_TYPE}-${DRIVER_MAJOR}_${DRIVER_VERSION}-1_amd64.deb"
echo "🧩 Tipo de driver detectado: $DRIVER_TYPE" | tee -a "$LOGFILE"
echo "📦 Nome base esperado do pacote: $PKG_EXPECT" | tee -a "$LOGFILE"

# 4️⃣ Lista pacotes NVIDIA instalados
echo "[1/6] Detectando pacotes NVIDIA instalados..." | tee -a "$LOGFILE"
PACOTES_VERSOES=$(dpkg-query -W -f='${Package} ${Version}\n' | grep -i nvidia)
if [[ -z "$PACOTES_VERSOES" ]]; then
    echo "❌ Nenhum pacote NVIDIA foi detectado no sistema." | tee -a "$LOGFILE"
    exit 1
fi
echo "$PACOTES_VERSOES" | tee -a "$LOGFILE"

# 5️⃣ Valida versões dos pacotes com o driver ativo
echo "[2/6] Verificando consistência de versões..." | tee -a "$LOGFILE"
INCONSISTENTES=0
while read -r PKG VER; do
    if [[ "$VER" != *"$DRIVER_VERSION"* && "$VER" != *"$DRIVER_MAJOR"* ]]; then
        echo "⚠️ Pacote $PKG ($VER) não coincide com o driver $DRIVER_VERSION" | tee -a "$LOGFILE"
        ((INCONSISTENTES++))
    fi
done <<< "$PACOTES_VERSOES"

if [[ "$INCONSISTENTES" -gt 0 ]]; then
    echo "⚠️ Foram encontrados $INCONSISTENTES pacotes fora da versão esperada. Abortando backup." | tee -a "$LOGFILE"
    exit 1
else
    echo "✅ Todos os pacotes NVIDIA correspondem à versão $DRIVER_VERSION" | tee -a "$LOGFILE"
fi

# 6️⃣ Cria diretório de backup e baixa pacotes
echo "[3/6] Gerando backups .deb..." | tee -a "$LOGFILE"
mkdir -p "$BACKUP_DIR"
PACOTES=($(echo "$PACOTES_VERSOES" | awk '{print $1}'))

for PKG in "${PACOTES[@]}"; do
    echo "  → Baixando pacote: $PKG" | tee -a "$LOGFILE"
    apt download "$PKG" -o=dir::cache="$BACKUP_DIR" >> "$LOGFILE" 2>&1
done

# 7️⃣ Corrige caso o apt salve os .deb na home
if [[ $(find "$BACKUP_DIR" -type f -name '*.deb' | wc -l) -eq 0 ]]; then
    FOUND_HOME=$(find "$HOME_DIR" -maxdepth 1 -type f -name '*.deb' | wc -l)
    if [[ "$FOUND_HOME" -gt 0 ]]; then
        echo "🔁 Movendo $FOUND_HOME arquivos .deb da home para o diretório de backup..." | tee -a "$LOGFILE"
        find "$HOME_DIR" -maxdepth 1 -type f -name '*.deb' -exec mv -v {} "$BACKUP_DIR"/ \; >> "$LOGFILE" 2>&1
    fi
fi

TOTAL_DEB=$(find "$BACKUP_DIR" -type f -name '*.deb' | wc -l)
if [[ "$TOTAL_DEB" -eq 0 ]]; then
    echo "❌ Nenhum .deb encontrado. Abortando backup." | tee -a "$LOGFILE"
    exit 1
fi
echo "✅ $TOTAL_DEB pacotes .deb salvos em $BACKUP_DIR" | tee -a "$LOGFILE"

# 8️⃣ Verificação de integridade com dpkg-deb
echo "[4/6] Validando integridade dos .deb baixados..." | tee -a "$LOGFILE"
ERROS_VERIF=0
for DEB in "$BACKUP_DIR"/*.deb; do
    PKG_NAME=$(dpkg-deb -f "$DEB" Package 2>/dev/null)
    PKG_VER=$(dpkg-deb -f "$DEB" Version 2>/dev/null)
    if [[ -z "$PKG_NAME" || -z "$PKG_VER" ]]; then
        echo "❌ Erro ao ler metadados de $DEB" | tee -a "$LOGFILE"
        ((ERROS_VERIF++))
    elif [[ "$PKG_VER" == *"$DRIVER_VERSION"* || "$PKG_VER" == *"$DRIVER_MAJOR"* ]]; then
        echo "✅ [$PKG_NAME] versão $PKG_VER OK" | tee -a "$LOGFILE"
    else
        echo "⚠️ [$PKG_NAME] versão $PKG_VER diferente de $DRIVER_VERSION" | tee -a "$LOGFILE"
        ((ERROS_VERIF++))
    fi
done

if [[ "$ERROS_VERIF" -gt 0 ]]; then
    echo "⚠️ Foram encontradas $ERROS_VERIF divergências nos pacotes .deb." | tee -a "$LOGFILE"
else
    echo "✅ Todos os pacotes .deb foram validados com sucesso." | tee -a "$LOGFILE"
fi

# 9️⃣ Testa cópia de restauração simulada
echo "[5/6] Simulando restauração..." | tee -a "$LOGFILE"
mkdir -p "$RESTORE_DIR"
find "$BACKUP_DIR" -maxdepth 1 -type f -name '*.deb' -exec cp -v {} "$RESTORE_DIR"/ \; >> "$LOGFILE" 2>&1
echo "✅ Cópia simulada concluída em $RESTORE_DIR" | tee -a "$LOGFILE"

# 🔟 Finaliza
echo "==== BACKUP SEGURO FINALIZADO COM SUCESSO ====" | tee -a "$LOGFILE"
echo "📦 Backup:  $BACKUP_DIR"
echo "📦 Restauração simulada: $RESTORE_DIR"
echo "📄 Log:     $LOGFILE"
