# PPS5

Console independente para PC x86-64 e máquinas virtuais, baseado no FreeBSD 14.4. Inclui interface em português, perfis locais, favoritos, recordes e os jogos Rota Astral, Pulso Neon e Farol Prismático.

O bootloader exibe o emblema original em modo de texto. Ao abrir a interface gráfica, o emblema aparece em cores completas. Uma tecla pula a animação. O instalador foi configurado para dispensar senhas obrigatórias e abrir o console com um usuário local comum. O SSH começa desativado.

## Experimentar

Abra `app/PPS5.html` em um navegador. Use as setas, Enter e Esc. A tecla Home abre o menu rápido. Controles com mapeamento padrão também podem navegar e jogar.

Para instalar em uma máquina virtual, anexe a ISO como CD/DVD, use um disco virtual vazio e escolha **Iniciar instalador**. O guia está em [installer/LEIA-ME.md](installer/LEIA-ME.md).

O PPS5 inclui vídeo básico para BIOS e UEFI e perfis opcionais de aceleração para GPUs Intel, AMD e NVIDIA. Veja os [comandos de configuração e recuperação](installer/LEIA-ME.md#aceleração-gráfica).

## Compilar no Windows

Use PowerShell 7, Node.js, curl e GNU xorriso. Coloque o xorriso no PATH ou informe o caminho completo ao executar `./build.ps1 -Xorriso <path>`. O script baixa a base oficial e os pacotes fixados no catálogo, valida as somas e cria a imagem em `dist/`.

Se já tiver a mídia oficial, coloque-a em `cache/freebsd-disc1.iso`. Se os pacotes fixados tiverem saído do espelho, extraia `/pps5/packages` da ISO da release anterior para `cache/packages`. O script verifica esse cache antes de baixar.

Para gerar novamente a logo, execute `./boot/render-logo.ps1`, `npm --prefix tools install` e `node tools/export-logo.cjs` a partir da raiz. Para testar a lógica da interface, execute `node tools/check-console.cjs`.

## Estado

Inicialização do menu verificada em máquinas virtuais BIOS e UEFI. A instalação gráfica completa continua pendente de validação de ponta a ponta. O PPS5 inclui jogos próprios para PC. Os componentes de terceiros mantêm seus avisos e licenças.

