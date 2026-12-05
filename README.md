# fel-mass-storage-h616

Utilitário para placas baseadas no SoC **Allwinner H616** que expõe a memória interna (eMMC ou cartão SD) como um dispositivo de armazenamento em massa USB (USB Mass Storage) para o computador host através do modo de recuperação **FEL**.

## Sobre o Projeto

Baseado no projeto original `fel-mass-storage`, este repositório contém os binários e scripts adaptados para a arquitetura sun50iw9 (Allwinner H616). Ao inicializar um kernel Linux mínimo e um U-Boot diretamente na memória RAM via USB OTG, o dispositivo passa a ser reconhecido pelo computador como um disco comum, permitindo leitura e gravação direta no armazenamento interno sem a necessidade de um sistema instalado ou remoção de chips.

### Casos de Uso
* **Recuperação (Unbrick):** Restaurar placas ou TV Boxes com bootloader ou sistema corrompido.
* **Gravação de Sistema:** Instalar imagens (Armbian, Linux embarcado, etc.) diretamente na memória eMMC soldada.
* **Backup:** Clonar partições ou extrair dados de dispositivos que não inicializam normalmente.

## Pré-requisitos

### Hardware
* Placa ou TV Box com processador **Allwinner H616** (ex: Orange Pi Zero 2, X96Q, T95, etc.).
* Cabo USB compatível com transferência de dados conectado à porta **USB OTG** da placa.
* Um método para colocar a placa em **modo FEL** (botão *Upgrade/Recovery*, curto nos pinos de clock/dados da NAND/eMMC ou cartão SD com boot FEL).

### Software (Host Linux)
Instale a ferramenta `sunxi-tools` no seu computador:

```bash
# Debian / Ubuntu
sudo apt update
sudo apt install sunxi-tools
```

## Como Usar

1. **Clone este repositório:**
   ```bash
   git clone https://github.com/JocsaFaleia11/fel-mass-storage-h616.git
   cd fel-mass-storage-h616
   ```

2. **Coloque a placa em modo FEL:**
   * Conecte o cabo USB OTG entre a placa e o computador mantendo o botão de recuperação pressionado (ou aplicando o método específico da sua placa).
   * Verifique se o dispositivo foi detectado pelo sistema (ID `1f3a:efe8`):
     ```bash
     lsusb | grep 1f3a:efe8
     ```

3. **Execute o script de carregamento:**
   ```bash
   sudo ./start.sh
   ```
   *(Ou execute o comando `sunxi-fel` diretamente conforme os arquivos disponíveis na raiz do projeto).*

4. **Acesse o armazenamento:**
   * Aguarde alguns segundos até que o kernel carregue na RAM e ative o gadget USB.
   * Verifique o novo dispositivo de bloco detectado no host:
     ```bash
     lsblk
     ```
   * A memória eMMC ou o cartão SD aparecerá como um novo disco (ex: `/dev/sdX`), pronto para ser gravado com `dd`, BalenaEtcher ou GParted.

## Avisos Importantes

* **Atenção ao gravar:** Certifique-se de identificar corretamente a letra da unidade (`/dev/sdX`) antes de usar comandos como `dd` para não sobrescrever o disco do seu computador.
* **Compatibilidade de DTB:** Diferentes placas H616 podem possuir mapeamentos distintos de pinos para eMMC/SD. Caso o armazenamento não apareça, pode ser necessário substituir o arquivo `.dtb` (Device Tree Blob) pelo correspondente ao modelo exato da sua placa.

## Licença

Este projeto é distribuído sob a licença GPL-2.0 (ou especifique a licença adotada no seu repositório). Baseado no trabalho da comunidade **linux-sunxi** e no projeto `fel-mass-storage`.
