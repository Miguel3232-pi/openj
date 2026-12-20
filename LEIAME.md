# OpenJ (versão 0.1)

Sistema baseado no Kubuntu 26.04 LTS, com visual e comportamento de Windows:
barra de tarefas com menu Iniciar, Explorador de arquivos, Lixeira, "Este computador",
Prompt de Comando, Chrome, programas .exe (Wine), instalador com a marca OpenJ
(usuário e senha, ou entrar direto sem senha) e a logo do hexágono roxo.

> **Aviso:** esta versão foi testada só em partes (veja "O que foi testado").
> O primeiro boot de verdade será o seu. Se algo falhar, me mande o log ou um print.

## 1. Coloque a sua tela azul
Troque o arquivo `branding/bluescreen.png` pela sua imagem (PNG, de preferência 1920x1080).
Se não trocar, vai uma tela azul provisória.

## 2. Gere a ISO pelo GitHub (não precisa de Linux)
1. Crie uma conta em github.com e um repositório **público** (o armazenamento grátis das ISOs só vale para repositórios públicos).
2. Extraia este zip, abra a pasta `openj-kit` e envie **o que está dentro dela** (não a pasta em si) para o repositório: **Add file → Upload files**, arrastando tudo.
   Se a pasta oculta `.github` não subir, use **Add file → Create new file**, digite o nome
   `.github/workflows/construir-iso.yml` e cole o conteúdo do arquivo de mesmo nome do kit.
3. Aba **Actions → Construir ISO do OpenJ → Run workflow**. Leva de 40 minutos a 1 hora e meia.
4. Quando terminar, baixe o arquivo **OpenJ-ISO** no fim da página da execução e extraia o zip (a ISO tem uns 5 GB).

## 3. Teste numa máquina virtual antes de gravar no pendrive
No VirtualBox: 4 GB de RAM (ou mais), disco de 40 GB, e marque **Habilitar EFI**.
Dê boot pela ISO e faça a instalação completa.

## 4. Grave no pendrive com o Rufus
Escolha a ISO e grave em **modo Imagem ISO**. Se o computador não iniciar pelo pendrive, grave de novo em **modo DD**.

## O que acontece depois de instalar
- No primeiro login o OpenJ monta a barra de tarefas e o papel de parede.
- No primeiro boot **com internet**, ele instala o Chrome e o Wine (leva alguns minutos; log em `/var/log/openj-firstboot.log`).
- Menu Iniciar: digite para pesquisar. "Notícias" abre o Google Notícias em janela própria.
- Tela azul: menu Iniciar → "Tela azul (teste)" (Esc fecha).
- Drivers: menu Iniciar → "Drivers".
- Alt+F4, Configurações e microfone (Configurações → Som) já vêm no KDE.

## O que foi testado
- Montagem do pacote `openj-desktop` (.deb) e checagem da sintaxe de todos os scripts.
- A geração da ISO, numa ISO de teste feita para simular as camadas do Kubuntu: o instalador foi
  editado, o menu de boot renomeado, e a ISO final manteve os boots BIOS e UEFI.

## O que NÃO foi testado (precisa do seu teste)
- A ISO real do Kubuntu 26.04, o boot e o instalador de verdade.
- O layout da barra de tarefas no Plasma real.
- Se o instalador aceita senha em branco (se não aceitar, use a opção de entrar direto ou uma senha curta).
- Chrome e Wine no primeiro boot.

## Se der erro
Na página do Actions, abra a etapa que ficou vermelha e me mande o texto do fim do log.
A etapa "Montar a ISO do OpenJ" mostra a estrutura da ISO, que ajuda a corrigir.

## Fora do alcance (por ser Linux)
Registro do Windows (regedit), pasta System32 de verdade e rodar todo programa do Windows.
A pasta `/OpenJ` tem `Usuários`, `Windows/System32` (decorativa) e `Programas`.
