# PPS5

O PPS5 é um sistema de console independente para PCs x86-64 e máquinas virtuais. Usa o FreeBSD 14.4 como base e abre uma interface em português com jogos próprios, suporte a controles no Firefox e perfis locais.

**[Baixar PPS5 0.5.1 (.iso)](https://github.com/gabrieloliveira2022go-cell/PPS5/releases/download/v0.5.1/PPS5-0.5.1-amd64.iso)**

[Ver versão e SHA-256](https://github.com/gabrieloliveira2022go-cell/PPS5/releases/tag/v0.5.1) · [Guia de instalação e recuperação](installer/LEIA-ME.md) · [Quadro público de acompanhamento](https://github.com/users/gabrieloliveira2022go-cell/projects/1)

![Tela inicial do PPS5 com o jogo Rota Astral em destaque](docs/screenshots/tela-inicial.png)

## O que vem no sistema

- Interface de boot própria com logo animada, início automático, menu avançado do FreeBSD, manutenção e vídeo de emergência.
- Instalação offline com vídeo básico para BIOS e UEFI. O console inicia na conta local `pps5`, sem senha obrigatória. O SSH vem desativado.
- Biblioteca com favoritos, recordes e tempo de jogo por perfil. O menu rápido permite pausar, reiniciar, ajustar o som e escurecer a tela.
- Rota Astral, um jogo de nave com obstáculos e coleta. Pulso Neon, um jogo de rebater a bola. Farol Prismático, um jogo de ativar sinalizadores antes do tempo acabar.
- Perfis opcionais de aceleração para GPUs Intel, AMD e NVIDIA. A instalação dos drivers requer internet, e a compatibilidade depende do modelo.
- Atalho para abrir a Steam pela Biblioteca. A configuração usa a camada de compatibilidade Linux do FreeBSD e requer internet. [Configurar a Steam](installer/LEIA-ME.md#steam)

| Rota Astral em jogo | Menu de boot em BIOS |
| --- | --- |
| ![Nave e obstáculos em Rota Astral](docs/screenshots/rota-astral.png) | ![Bootloader PPS5 com opção de vídeo de emergência](docs/screenshots/menu-de-boot.png) |

A tela inicial foi capturada no PPS5 0.4.2 instalado em uma máquina virtual. A captura de Rota Astral foi feita no navegador, e a imagem do menu de boot é da VM.

## Instalar ou experimentar

Para instalar em uma VM, use 4 GB de RAM e um disco virtual vazio de 12 GB ou mais. Anexe a ISO como CD/DVD, escolha **Iniciar instalador**, conclua a instalação, ejete a ISO e reinicie.

Na ISO, **Experimentar modo Live** abre um terminal temporário sem pedir usuário ou senha. Digite `exit` para voltar ao menu da ISO. Instale o PPS5 para usar a interface gráfica, os jogos e a Steam.

No console, as setas movem o foco, Enter confirma, Esc volta e Home abre o menu rápido. Controles com mapeamento padrão também podem navegar e jogar.

No sistema instalado, `pps5-video status` mostra as GPUs detectadas. Veja o [guia de aceleração gráfica](installer/LEIA-ME.md#aceleração-gráfica) para escolher um driver e recuperar o vídeo.

## Código e compilação

O bootloader é escrito em Lua. A sessão gráfica usa Xorg, Openbox, Firefox em modo quiosque e um servidor Python que serve a interface localmente. A interface e os jogos são escritos em HTML, CSS e JavaScript.

No Windows, use PowerShell 7, Node.js, curl e GNU xorriso. Execute `./build.ps1` ou informe o caminho do xorriso com `./build.ps1 -Xorriso <path>`. O script verifica as somas da base oficial, dos pacotes fixados no catálogo e da interface da versão publicada antes de criar a ISO em `dist/`.

Se já tiver a mídia oficial, coloque-a em `cache/freebsd-disc1.iso`. Se os pacotes fixados tiverem saído do espelho, extraia `/pps5/packages` da ISO da release anterior para `cache/packages`. O script verifica esse cache antes de baixar.

Para gerar novamente a animação de boot, execute `./boot/render-logo.ps1`, `npm --prefix tools install` e `node tools/export-logo.cjs cache/boot.gif` a partir da raiz. Depois de compilar a ISO, execute `node tools/check-console.cjs` para testar a lógica da interface.

## Validação e licenças

O menu de boot foi verificado em máquinas virtuais BIOS e UEFI. Em uma VM BIOS com disco vazio, a instalação offline e a verificação das dependências foram concluídas. O PPS5 0.4.2 abriu a tela inicial nessa VM com o iniciador atualizado. A interface e os três jogos passaram pelos testes no navegador. A aceleração em GPUs físicas ainda aguarda validação.

O FreeBSD, o Firefox e os demais componentes de terceiros mantêm seus avisos e licenças. Consulte o arquivo `/COPYRIGHT` na ISO e os avisos dos respectivos pacotes.

