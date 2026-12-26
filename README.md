<p align="center">
  <img src="Imagem.jpg" alt="Banner do Nitro OS" width="100%" />
</p>

# Nitro OS

Sistema operacional feito em Lua para o mod **OpenComputers** no Minecraft 1.7.10.
Versão atual: **1.67**.

---

## 📌 Visão Geral

O **Nitro OS** roda em computadores com pouca memória (384 KB de RAM) e traz uma interface gráfica com janelas, menu, área de trabalho, aplicativos próprios e uma loja de apps.

---

## 💻 Recursos

- 🖥️ **Interface gráfica:** área de trabalho com ícones, menu ◆ Nitro, barra de tarefas, janelas que podem ser arrastadas, minimizadas e maximizadas.
- 🎨 **Temas e papéis de parede:** Vermelho Nitro, Azul, Roxo, **Halloween** e **Natal**. Papéis de parede em imagem, cor sólida ou vídeo em quadros.
- 🌙 **Protetor de tela:** depois de 2 minutos parado, aparece **chuva de caracteres** ou **tela preta** (escolha em Configurações → Personalização).
- 🔒 **Segurança:**
  - Tela de bloqueio (**Ctrl+L**, pelo menu, ou automático depois de X minutos parado).
  - Senha com bloqueio de **5 minutos** depois de 3 tentativas erradas (o tempo dobra a cada novo ciclo, até 30 minutos).
  - Antivírus que analisa o código antes de instalar ou executar, com painel de cartões e histórico.
  - **Modo seguro:** segure **Shift** ao ligar para iniciar sem os apps instalados.
  - **Nitro SOS:** depois de 3 falhas seguidas no boot, abre um modo de emergência que confere os arquivos do sistema e repara só depois de confirmação.
  - Permissões por app: rede sem fio, portas próprias, rede com fio e criação de arquivos pedem aprovação (S, U, N ou Esc), e podem ser revogadas em Configurações → Privacidade.
- 🌐 **Rede Local:** conversa com outros computadores por perto (mensagens e arquivos), com antivírus no recebimento. Compatível com o OpenOS (`openos/rede_local.lua`).
- 🛠️ **Ferramentas de código:** Editor Lua com realce de sintaxe e números de linha, e biblioteca de trechos de código.
- 📋 **Área de transferência global:** o texto copiado com Ctrl+Insert num editor pode ser colado com Shift+Insert ou com o botão do meio no Terminal e na Rede Local.
- 🧠 **Gerenciamento de RAM:** antes de abrir um app, o sistema libera memória que não está em uso. Sem RAM suficiente, o app não abre e um aviso aparece. Com pouca RAM livre, aparece um aviso para fechar apps.
- 💾 **Backup antes de atualizar:** o atualizador copia os arquivos atuais para `/backup` antes de trocar qualquer coisa, e restaura a partir dele se algo falhar.
- 💾 **Recuperação pela BIOS:** a tela **Nitro BIOS** aceita F9 (menu de recuperação em estilo PhoenixBIOS) e F10 (reparar o sistema).
- 🔔 **Avisos rápidos:** apps podem mostrar um aviso no canto da tela, que some sozinho depois de alguns segundos.

---

## 📱 Aplicativos Nativos

- **Arquivos:** navega pelo disco, abre, cria, renomeia, move, copia e apaga arquivos e pastas. Arquivos do sistema (`/init.lua`, `/nitro`) são protegidos.
- **Editor de Texto:** edita arquivos de texto, com copiar e colar (Ctrl+Insert / Shift+Insert) e colar com o botão do meio.
- **Editor Lua:** edita código com cores por tipo de palavra, números de linha e indentação automática. Não executa o código.
- **Notas:** anotações guardadas em `/notas`.
- **Calculadora:** operações básicas, percentagem e teclado.
- **Monitor do Sistema:** RAM, energia e tempo ligado.
- **Terminal seguro:** comandos de arquivos e rede (`ls`, `cd`, `cat`, `cp`, `mv`, `touch`, `echo`, `tail`, `mkdir`, `rm`, `net`, `ping`, `apps`, `install`, `history`, `help` e outros). Não executa código digitado.
  - **Apelidos:** `alias <nome> <comando>` cria um atalho, `alias` lista e `unalias <nome>` apaga. Ficam salvos em `/nitro/aliases.txt`.
  - **Comandos de app:** `/nomedoapp comando args` roda um comando declarado por um app instalado, sem abrir a janela.
- **Rede Local:** procura computadores, envia mensagens e arquivos, e bloqueia remetentes quando necessário.
- **Impressora 3D:** dois modos. **Fixos** imprime modelos prontos (cubo, pilar, placa, escada). **Grade** monta um modelo livre em 12 camadas de 8×8 células, pintado com pedra, pedregulho, madeira ou ferro. Células vizinhas da mesma cor viram uma caixa só, para gastar menos blocos.
- **Configurações:** categorias Sistema, Rede, Personalização, Aplicativos, Contas, Hora e idioma, Privacidade e Atualização.
- **Atualizar Nitro OS:** verifica e instala a versão nova a partir do GitHub. Se houver reinício pendente, o item **Reiniciar** do menu mostra **[!]**.
- **Trocar Fundo:** escolhe o papel de parede.
- **GitDown:** baixa arquivos do GitHub para `/Download`. Pode executar com acesso total ou em modo restrito.
- **Antivírus:** analisa arquivos `.lua` em busca de padrões perigosos, sem executá-los. Painel com cartões para vírus, conta, rede, apps, integridade e desempenho.
- **AppStore:** loja com abas (Início, Apps, Atualizar, Remover), busca, categorias e análise de segurança antes de instalar.
- **Meus Apps:** lista os apps instalados em `/apps`.

---

## 🧩 Apps externos e segurança

- **Pastas de apps:** `/apps` e `/nitro/apps`. O sistema aceita arquivos `.lua` soltos ou pastas com um `app.lua` dentro.
- **Nome e descrição:** o app declara no começo do arquivo:
  ```lua
  -- name: Meu App
  -- desc: O que ele faz
  ```
- **Ambiente restrito:** apps instalados não têm acesso ao sistema. Eles usam a API `nitro`, que permite:
  - desenhar na tela e ler o tamanho da tela (`nitro.put`, `nitro.rect`, `nitro.gpu`);
  - ler arquivos só de `/apps` e `/Download`, e gravar só em `/Download`;
  - criar pastas só dentro de `/Download` (`nitro.mkdir`);
  - guardar configurações em `/cfg/<app>/` (`nitro.cfg.save` e `nitro.cfg.load`);
  - criar arquivos de texto em `/` (`nitro.files.create`), com permissão;
  - abrir outros apps do sistema (`nitro.window.open`), no máximo 5 por sessão;
  - usar a rede sem fio na porta 4343, ou portas próprias de 5000 a 5999, com permissão para cada porta (`nitro.net`);
  - usar a placa com fio, com as mesmas regras de portas (`nitro.wired`);
  - mostrar avisos rápidos (`nitro.notify`), até 6 por minuto;
  - acessar a internet só em sites do GitHub;
  - esperar eventos com `nitro.pull`.
  Não há acesso a `component`, `computer`, `os`, `debug` nem `load`.
- **Mensagens da rede:** cada app só recebe mensagens das portas que ele abriu.
- **Instalação segura:** a AppStore e o Terminal (`install`) analisam o código com o antivírus antes de gravar em `/apps`.

---

## 🔌 API `nitro` (referência rápida)

Os apps da AppStore recebem a tabela `nitro`. Estas são as funções e os limites atuais.

| Função | O que faz | Limite |
| :--- | :--- | :--- |
| `nitro.put(x, y, texto, cor, fundo, largura)` | Escreve texto | Coordenadas da **tela**: some `self.x` e `self.y` |
| `nitro.rect(x, y, w, h, cor)` | Preenche retângulo | Coordenadas da **tela** |
| `nitro.colors` | Cores do tema: text, dim, accent, ok, warn, err, bg, panel, barbg | Use em vez de cores fixas |
| `nitro.gpu` | Resolução e cores da placa de vídeo | Só leitura de tamanho |
| `nitro.pull(segundos)` | Espera um evento | Use em toda espera |
| `nitro.uptime()` | Tempo ligado em segundos (para medir tempo de resposta) | Só leitura |
| `nitro.sysinfo()` | Memória livre e total, disco usado e total, energia e tempo ligado | Só leitura; campos ausentes se o mod não informar |
| `nitro.readFile(caminho)` | Lê arquivo | Só `/apps` e `/Download` |
| `nitro.listDir(caminho)` | Lista pasta | Só `/apps` e `/Download` |
| `nitro.writeFile(caminho, texto)` | Grava arquivo | Só `/Download`, máx. 64 KB |
| `nitro.mkdir(caminho)` | Cria pasta | Só dentro de `/Download` |
| `nitro.cfg.save(app, tabela)` / `nitro.cfg.load(app)` | Configurações do app | Em `/cfg/<app>/`, máx. 16 KB |
| `nitro.files.create(caminho, texto)` | Cria arquivo de texto em `/` | Pede permissão; nunca sobrescreve |
| `nitro.window.open(app)` | Abre outro app do sistema | Máx. 5 por sessão |
| `nitro.net` | Rede sem fio: `card()`, `id()`, `door(porta)`, `sendDoor(endereço, porta, texto)` | Porta 4343 ou 5000 a 5999; cada porta pede permissão |
| `nitro.wired` | Placa com fio: `card()`, `door(porta)`, `send(endereço, porta, texto)` | Mesmas regras de portas |
| `nitro.notify(texto, tipo)` | Aviso no canto da tela | Até 40 caracteres; máx. 6 por minuto |
| `nitro.web(url)` | Baixa texto | Só `raw.githubusercontent.com` e `api.github.com`; máx. 64 KB |
| `nitro.ia(prompt)` | Envia texto à IA local e devolve o texto da resposta | Só `http://127.0.0.1:8080/ia`; prompt máx. 1000 caracteres; resposta máx. 8 KB; 15 s; 1 pedido por vez; pede permissão |

**Regras das portas:**
- Um app só pode **enviar** por uma porta que ele mesmo abriu com `door`. Por isso, quem envia para outro computador também abre a porta de destino antes.
- Um app só **recebe** mensagens das portas que abriu.
- Cada porta pede permissão na primeira vez (**S** sempre, **U** uma vez, **N** bloquear, **Esc** recusar nesta sessão).

**Comandos de app:** um app pode declarar uma tabela `commands`. Cada função recebe os argumentos e devolve um texto, e o Terminal roda com `/nomedoapp comando args`, sem abrir a janela.

**Janelas de app:** o app declara `title`, `w`, `h`, `body(self, nitro)`, e opcionalmente `onKey`, `onTouch`, `onModem` e `live`. Dentro de `body`, o desenho usa `self.x` e `self.y` como origem.

---

## ⚠️ Códigos de erro (MX-XXX)

| Código | Descrição (Português) | Description (English) |
| :--- | :--- | :--- |
| **MX-203** | Sistema corrompido | System corrupted |
| **MX-204** | Sistema sem RAM | System out of RAM |
| **MX-205** | Falha ao atualizar | Update failed |
| **MX-206** | Problema no boot do sistema | System boot problem |
| **MX-207** | Problema em app ou usuário | App or user problem |
| **MX-208** | Erro desconhecido | Unknown error |
| **MX-209** | Falha na interface (GUI) | Interface (GUI) failure |
| **MX-210** | Falha no kernel | Kernel failure |
| **MX-211** | Possível vírus no sistema | Possible virus in the system |

---

## 🔄 Como instalar ou reparar

**Opção 1 – pela Nitro BIOS (recomendada)**
1. Ligue o computador e aperte **F10** (Reparar): baixa `init.lua` e `boot.lua` do GitHub e grava no disco.
2. Ou aperte **F9** (Recuperação) e escolha **Reinstalar** para usar o instalador completo.

**Opção 2 – pelo OpenOS**

Instalar o sistema (o lançador baixa o instalador):
```bash
rm /init.lua
wget -f https://raw.githubusercontent.com/pmiguel10766-stack/-opencomputers-script/refs/heads/main/installer.lua /init.lua
reboot
```

Gravar a BIOS (só se precisar atualizar a EEPROM):
```bash
wget -f https://raw.githubusercontent.com/pmiguel10766-stack/-opencomputers-script/refs/heads/main/nitro_bios.lua nitro_bios.lua
flash nitro_bios.lua "Nitro BIOS"
rm nitro_bios.lua
reboot
```

**Atualizar um sistema já instalado:** abra **Configurações → Atualizar Nitro OS → Verificar atualização → Atualizar agora**.

---

## 📝 Histórico recente

- **1.67:** Indicador de bateria na barra de tarefas (opcional, desligado por padrão): mostra ícone e % só com leitura válida de energia; sem leitura mostra `[----] --%`. Ativa em Configurações → Personalização.
- **1.66:** Editor de Texto e Editor Lua com quebra de linha automática (linhas longas quebram na largura da janela). Cursor, rolagem e clique acompanham a quebra.
- **1.65:** comando `oppm install <nome>` no Terminal (mesma instalação segura do `install`).
- **1.64:** Configurações → Hora e idioma: ajuste manual de hora (+/-15 min, zerar) e fuso (Padrão, Brasília, Eastern, Pacífico). O relógio do desktop e o bloqueio usam a hora ajustada.
- **1.63:** AppStore baixa o ícone 8×6 dos apps com `logo = true` (Logo/<icon_id>.lua), valida e guarda em `/nitro/icons/`; o desktop usa esse ícone.
- **1.62:** Monitor do Sistema (nativo, em `nitro/sys/`): RAM, disco, energia e tempo ligado; CPU marcada como n/d.
- **1.61:** `nitro.sysinfo()` na API dos apps (memória, disco, energia e tempo ligado; só leitura).
- **1.60:** tela de bateria no boot: com 5% ou menos de energia, mostra bateria vazia por 3 segundos (só se o computador informar a energia).
- **1.59:** `nitro.uptime()` na API dos apps (tempo ligado em segundos, só leitura).
- **1.58:** Configurações → Aplicativos: "Iniciar app ao ligar" (abre um app escolhido ao iniciar, com checagem de RAM).
- **1.57:** Terminal com rolagem da saída: PageUp, PageDown, Home, End e roda do mouse.
- **1.56:** comando `oppm list` e `oppm info <nome>` no Terminal (lê o índice da AppStore).
- **1.55:** Impressora 3D: grade com células sólidas, moldura e ponto nas células vazias.
- **1.54:** `nitro.ia(prompt)`: IA local (servidor no mesmo computador), com permissão por app.
- **1.53:** Impressora 3D com modo **Grade** (12 camadas, pintura por célula, paleta e limpeza por camada).
- **1.52:** correção de manifesto e arquivos do núcleo para o atualizador.
- **1.51:** o núcleo ficou dentro do limite de variáveis locais do OpenComputers (correção do erro MX-203).
- **1.50:** correção do erro MX-208 causado pela função de coleta de lixo, que não existe no OpenComputers.
- **1.49:** protetor de tela (chuva de caracteres ou tela preta), em Configurações → Personalização.
- **1.48:** área de transferência no Terminal e na Rede Local (Shift+Insert e botão do meio).
- **1.47:** apelidos no Terminal (`alias`, `unalias`), salvos em `/nitro/aliases.txt`.
- **1.46:** gerenciamento de RAM: limpeza antes de abrir apps, aviso de RAM baixa.
- **1.45:** backup completo em `/backup` antes de atualizar, com restauração se algo falhar.
- **1.44:** comandos de app pelo Terminal (`/nomedoapp comando`).
- **1.43:** correção dos métodos (`self:_init`) em apps instalados.
- **1.42:** API da placa com fio (`nitro.wired`), com as mesmas regras das portas.
- **1.41:** avisos rápidos na tela (`nitro.notify`).
- **1.40:** o Explorador de Arquivos não apaga, renomeia, cria nem move nada em `/init.lua` ou `/nitro`.
- **1.39:** portas próprias de app (5000 a 5999), e mensagens entregues só às portas do próprio app.
- **1.38:** `pcall` liberado no ambiente dos apps; recorde do jogo protegido quando não há `nitro.cfg`.
- **1.37:** `nitro.mkdir` (só dentro de `/Download`).
- **1.36:** configurações por app em `/cfg/<app>/` (`nitro.cfg`).
- **1.35:** abrir outros apps (`nitro.window`) e criar arquivos de texto (`nitro.files.create`), com permissão.
- **1.34:** reinício pendente depois da atualização, com **[!]** no menu.
- **1.33:** modo seguro: segure Shift ao ligar.
- **1.32:** API de rede (`nitro.net`) com permissão na porta 4343.
- **1.31:** Nitro SOS: modo de emergência depois de 3 falhas no boot.
- **1.30:** apps instalados rodam em ambiente restrito (API `nitro`).
- **1.29:** bloqueio de 5 minutos depois de 3 senhas erradas.
- **1.28:** colar com o botão do meio nos editores.
- **1.27:** Enter e quebra de linha corrigidos nos editores.
- **1.26:** Editor Lua com realce e números de linha.
- **1.25:** temas Halloween e Natal.
- **1.23:** Terminal com `cp`, `mv`, `touch`, `echo`, `tail`, `net`, `ping`, `apps`, `history`, `help` e `install`.
- **1.21:** tela de bloqueio (Ctrl+L, menu e automático).
- **1.19:** AppStore com abas, busca, categorias e atualização.
- **1.17:** copiar e colar no Editor de Texto (Ctrl+Insert e Shift+Insert).
