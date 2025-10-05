# 🛡️ Linux NVIDIA Protect  
### Backup, validação e atualização segura dos drivers NVIDIA no Linux

![Bash](https://img.shields.io/badge/Shell-Bash-blue?logo=gnu-bash)
![Debian](https://img.shields.io/badge/Tested%20on-Debian%2012-red?logo=debian)
![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)

---

O **Linux NVIDIA Protect** é um projeto de scripts Bash voltado para **administradores Linux e usuários avançados** que precisam garantir a **integridade e segurança das atualizações de drivers NVIDIA**.  

O projeto nasceu de uma série de testes práticos em ambientes Debian, evoluindo para uma solução automatizada, validada e capaz de evitar falhas críticas durante atualizações de GPU.

---

## ⚙️ Recursos principais

- 🔍 **Detecção automática** da versão e tipo do driver (`open` ou `proprietário`);
- 🧩 **Backup completo** dos pacotes `.deb` antes de qualquer atualização;
- 🧪 **Validação com `dpkg-deb`** para garantir integridade dos pacotes;
- 🧠 **Filtro inteligente** que ignora pacotes genéricos, evitando falsos positivos;
- 📬 **Envio automático de relatórios por e-mail** (`msmtp` ou `mailutils`);
- 📄 **Logs detalhados** e cópia simulada de restauração;
- 🕒 **Agendamento automático via `cron`**.

---

## 🧠 Propósito do projeto

Atualizar drivers NVIDIA no Linux pode quebrar o ambiente gráfico caso ocorra incompatibilidade de kernel ou módulos.  
Este projeto foi criado para **proteger o sistema**, fornecendo mecanismos de:

- Backup automático antes de qualquer modificação;  
- Validação real de integridade e compatibilidade;  
- Alerta preventivo por e-mail;  
- Futuro rollback automático (em desenvolvimento).

---

## 🧩 Estrutura do projeto


---

## 🔍 Propósito de cada script

| Script | Propósito | Nível de segurança | Observações |
|--------|------------|-------------------|--------------|
| **`verifica_nvidia.sh`** | Faz varredura semanal de atualizações e envia alerta. | 🔒 Seguro | Ideal para agendamento via `cron`. |
| **`testa_nvidia_seguro.sh`** | Simula o backup completo (sem alterar o sistema). | 🧪 Totalmente seguro | Teste inicial da estrutura de diretórios. |
| **`testa_nvidia_seguro_fast.sh`** | Teste rápido com poucos pacotes. | 🧪 Seguro | Foco em desempenho e tempo de execução. |
| **`testa_nvidia_autodetect.sh`** | Detecta automaticamente pacotes NVIDIA instalados. | 🧩 Semi-automático | Primeira versão autônoma. |
| **`atualiza_nvidia_seguro.sh`** | Atualiza drivers NVIDIA com backup e rollback controlado. | ⚙️ Real | Usa `apt-mark hold/unhold` com logs. |
| **`backup_nvidia_seguro.sh`** | Backup validado, aborta em inconsistências. | 🔒 Alta segurança | Versão base de validação de pacotes. |
| **`backup_nvidia_seguro_final.sh`** | Versão final, validada com `dpkg-deb`, filtro inteligente e e-mail limpo. | ✅ Segurança máxima | Ignora pacotes genéricos e envia relatório limpo. |

---

## 🧬 Linha do tempo da evolução

| Fase | Script(s) | Avanço técnico | Resultado |
|------|------------|----------------|------------|
| 🧩 **Fase 1 – Testes Iniciais** | `testa_nvidia_seguro.sh`, `testa_nvidia_seguro_fast.sh` | Criação dos primeiros testes simulados. | Estrutura validada e segura. |
| ⚙️ **Fase 2 – Autodetecção** | `testa_nvidia_autodetect.sh` | Identificação automática de pacotes NVIDIA via `dpkg-query`. | Autonomia e redução de erros manuais. |
| 🔄 **Fase 3 – Atualização Segura** | `atualiza_nvidia_seguro.sh` | Processo de atualização controlado com backup e hold. | Atualização sem risco de falha de módulo. |
| 🧱 **Fase 4 – Backup Validado** | `backup_nvidia_seguro.sh` | Implementação da verificação de consistência entre pacotes e driver ativo. | Base de backup confiável. |
| 🧠 **Fase 5 – Versão Final** | `backup_nvidia_seguro_final.sh` | Validação por `dpkg-deb`, e-mail limpo e filtro anti–falso positivo. | Sistema seguro e auditável. |

---

## 🚀 Instalação

```bash
git clone git@github.com:otluiz/linux-nvidia-protect.git
cd linux-nvidia-protect
sudo ./install.sh


