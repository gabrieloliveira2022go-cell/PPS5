# PPS5 0.3.2

ISO de instalação para PC x86-64 e máquina virtual, com FreeBSD 14.4 e um ambiente original de console. A mídia inclui a base e os pacotes gráficos para instalar sem internet.

1. Inicie a VM pela ISO, selecione **Iniciar instalador** no bootloader PPS5 e depois **Install**. Use um disco virtual vazio, 4 GB de memória e vídeo compatível com FreeBSD.
2. Escolha o disco virtual e siga as opções de particionamento. O instalador não exige a criação de senhas. Os pacotes do PPS5 podem demorar alguns minutos para instalar.
3. Ejete a ISO e reinicie. O PPS5 abre automaticamente na conta local pps5, sem privilégios administrativos. O acesso remoto por SSH vem desativado.
4. Use setas, Enter e Esc, ou um controle que o Firefox reconheça com mapeamento padrão. A tecla Home e o botão de menu do controle abrem o menu rápido. Alt+F4 fecha a sessão gráfica no Openbox. Alt+F2 abre outro console para manutenção.

## Conteúdo

A logo é animada antes de o menu de boot aparecer. Pressione uma tecla para pular a animação. O menu tem atalhos de 1 a 5, navegação com J e K e acesso ao prompt e ao menu avançado do FreeBSD. Espaço interrompe a contagem automática. No sistema instalado, a primeira opção passa a iniciar o PPS5.

Rota Astral, Pulso Neon e Farol Prismático. Os perfis locais têm favoritos, recordes e tempo de jogo próprios. O menu rápido permite pausar, recomeçar, abrir a biblioteca, ajustar o som ou escurecer a tela. A opção de escurecer a tela pausa a partida e deixa o computador ligado.

## Recuperação

Se o instalador relatar falha nos pacotes gráficos, use a opção de manutenção local no bootloader para acessar o FreeBSD. O comando pps5-setup permite instalar os pacotes dos repositórios do FreeBSD caso a rede esteja disponível. Para problemas de vídeo, consulte o capítulo X Window System no manual do FreeBSD.

PPS5 é um projeto independente para PC. O FreeBSD, o Firefox e os demais componentes de terceiros mantêm suas licenças e avisos. Consulte /COPYRIGHT na ISO e os avisos dos respectivos pacotes e projetos.
