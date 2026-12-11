# PPS5 0.5.2

ISO de instalação para PC x86-64 e máquina virtual, com FreeBSD 14.4 e um ambiente original de console. A mídia inclui a base e os pacotes gráficos para instalar sem internet.

1. Inicie a VM pela ISO, selecione **Iniciar instalador** no bootloader PPS5 e depois **Install**. Use um disco virtual vazio, 4 GB de memória e vídeo compatível com FreeBSD.
2. Escolha o disco virtual e siga as opções de particionamento. O instalador não exige a criação de senhas. Os pacotes do PPS5 podem demorar alguns minutos para instalar.
3. Ejete a ISO e reinicie. O PPS5 abre automaticamente na conta local pps5, sem privilégios administrativos. O acesso remoto por SSH vem desativado.
4. Use setas, Enter e Esc, ou um controle que o Firefox reconheça com mapeamento padrão. A tecla Home e o botão de menu do controle abrem o menu rápido. Alt+F4 fecha a sessão gráfica no Openbox. Ctrl+Alt+F2 troca para outro terminal virtual.

## Conteúdo

Na ISO, escolha **Experimentar modo Live** no bootloader ou **Live System** no instalador. O modo Live abre um terminal temporário sem pedir usuário ou senha. Digite `exit` para voltar ao menu da ISO. A interface gráfica, os jogos e a Steam estão disponíveis no sistema instalado.

A logo é animada antes de o menu de boot aparecer. Pressione uma tecla para pular a animação. O menu tem atalhos de 1 a 6, navegação com J e K e acesso ao prompt e ao menu avançado do FreeBSD. Espaço interrompe a contagem automática. No sistema instalado, a primeira opção passa a iniciar o PPS5.

Rota Astral, Pulso Neon e Farol Prismático. Os perfis locais têm favoritos, recordes e tempo de jogo próprios. O menu rápido permite pausar, recomeçar, abrir a biblioteca, ajustar o som ou escurecer a tela. A opção de escurecer a tela pausa a partida e deixa o computador ligado.

## Aceleração gráfica

A instalação offline inclui os drivers básicos para UEFI e BIOS. Os perfis de aceleração são opcionais e baixam os pacotes dos repositórios do FreeBSD. A compatibilidade depende do modelo da GPU.

Com um único monitor e um driver que informa o modo preferido, a sessão gráfica usa essa resolução ao iniciar. Em um terminal da própria sessão Xorg, `pps5-video resolution` lista as saídas e os modos disponíveis. Se a lista mostrar `HDMI-1` e `1920x1080`, `pps5-video resolution HDMI-1 1920x1080` aplica esse modo na sessão atual.

1. Abra **Modo de manutenção** pelo menu de boot. Pressione Enter para abrir o shell de root. Se o sistema de arquivos estiver somente para leitura, use `mount -uw /`. Se a rede já estiver configurada, `service netif start` e `service routing start` a iniciam nesse modo.
2. Execute `pps5-video status` para consultar as GPUs detectadas. Escolha um perfil e confirme a instalação dos pacotes.
3. Reinicie para carregar o driver.

| GPU | Comando |
| --- | --- |
| Intel compatível com i915 | `pps5-video setup intel` |
| AMD compatível com AMDGPU | `pps5-video setup amd` |
| AMD compatível com Radeon KMS | `pps5-video setup amd-legacy` |
| NVIDIA compatível com o driver atual | `pps5-video setup nvidia` |
| NVIDIA compatível com o driver 470 | `pps5-video setup nvidia-470` |

`pps5-video setup auto` sugere o perfil padrão quando detecta uma única GPU Intel ou AMD. Para AMD antiga e para notebooks com vídeo híbrido, confira o modelo antes de escolher. As listas de modelos e drivers estão no [manual do FreeBSD](https://docs.freebsd.org/en/books/handbook/x11/#x-graphic-card-drivers).

## Steam

1. Conecte o PPS5 à internet. Se precisar de aceleração gráfica, configure primeiro o perfil da sua GPU.
2. Abra **Modo de manutenção** no bootloader. No shell de root, monte o disco para escrita com `mount -uw /`. Se a rede já estiver configurada, inicie-a com `service netif start` e `service routing start`.
3. Execute `pps5-steam-setup`, confirme a instalação dos pacotes e reinicie.
4. Abra **Biblioteca** e selecione **Abrir Steam**. Aguarde o download inicial e entre com sua conta Steam.

A configuração opcional usa Linuxulator e o pacote comunitário `linux-steam-utils`. Ela habilita montagem e chroot por usuários sem privilégios, conforme exigido pelo pacote. A conta local `pps5` executa o cliente. O componente web da Steam roda com o sandbox desativado nessa camada. A compatibilidade depende do hardware e do jogo. Consulte a [documentação do projeto de compatibilidade](https://github.com/shkhln/linuxulator-steam-utils).

Se o cliente falhar, confira `~/.local/share/pps5/steam.log` na conta de jogos.

## Recuperação

Se o vídeo falhar depois da ativação de um perfil, escolha **Vídeo de emergência** no bootloader. A opção ignora o módulo selecionado pelo PPS5 e força vídeo básico naquela inicialização. Para desativar o perfil nos próximos boots, execute `pps5-video safe` como root no modo de manutenção.

Se o instalador relatar falha nos pacotes gráficos, o comando `pps5-setup` pode instalar os pacotes dos repositórios do FreeBSD caso a rede esteja disponível.

PPS5 é um projeto independente para PC. O FreeBSD, o Firefox e os demais componentes de terceiros mantêm suas licenças e avisos. Consulte /COPYRIGHT na ISO e os avisos dos respectivos pacotes e projetos.
