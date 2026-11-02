# OrcaSlicer K1C + CFS: estado do projeto

Notas do fork. Esta Wiki é um repositório separado do código, então nada daqui entra em PR para o OrcaSlicer. Atualizada em 2026-11-01.

## Onde está cada coisa

- **Tudo junto:** branch [`release/k1c-cfs`](https://github.com/sandman21vs/OrcaSlicer-k1c-cfs/tree/release/k1c-cfs). Cada commit é uma melhoria, pronta para virar PR.
- **Releases:** [página de releases](https://github.com/sandman21vs/OrcaSlicer-k1c-cfs/releases). O mais recente é o [`v0.4.0-k1c-cfs`](https://github.com/sandman21vs/OrcaSlicer-k1c-cfs/releases/tag/v0.4.0-k1c-cfs).
- **PRs abertos no Orca:** [#17088](https://github.com/OrcaSlicer/OrcaSlicer/pull/17088) (Load, Unload e refresh) e [#17109](https://github.com/OrcaSlicer/OrcaSlicer/pull/17109) (layout completo e níveis).
- **Plano antigo:** [#14417](https://github.com/OrcaSlicer/OrcaSlicer/pull/14417), fechado. O mantenedor pediu PRs pequenos, de um assunto só, sobre o `main` atual.

## O que falta levar para o Orca

Commits da `release/k1c-cfs`, do menor para o maior. Espere os PRs abertos serem aceitos antes de abrir outros, como pede o `CONTRIBUTING.md`.

| Melhoria | Commit | Observação |
|---|---|---|
| Manter a porta salva | `78d0cc3ffa` | Bug real, o melhor próximo PR |
| Cores no menu Change Filament no macOS | `084d84b207` | Sem relação com CFS |
| Enviar sem imprimir | `01d8b9eefb` | Adiciona textos à interface |
| Seguir mudanças de slot feitas fora do app | `98be7cf13f` | Depende do #17088 |
| Câmera no Device | `6957412e51` | Inclui refresh genérico de Moonraker |
| Storage no Device | `c2e9410551`, `398dc2c4a2`, `340d716ea9` | O maior; o crash do `Tabbook` só aparece com esse painel |
| Seleção de cores na janela da Bambu | `c86729264b` | Na branch da v0.4 |
| Auto Refill | `43ba5c917b` | Na branch da v0.4; troca real testada na K1C |
| Slot sem material | `c2d6bcfa6c`, `fa6d250c02` | Na branch da v0.4 |
| Textos das configurações da CFS | `88f55baaed` | Na branch da v0.4; adiciona textos à interface |
| Perfil do slot que não está ativado | `9edff51964` | Na branch da v0.4 |
| Moonraker na porta 7125 | `8054f43ef4` | Na branch da v0.4 |
| Umidade e temperatura da CFS | `e359f570c7` | Na branch da v0.4 |
| Avisos da tela da K1C | `2b0c84605d` | Na branch da v0.4; ainda sem aviso real testado |
| Busca na rede no Device | `132173e634` | Na branch da v0.4; depende do `8054f43ef4` |

Cada PR parte de um `main` novo. Use `git cherry-pick` do commit e resolva o que mudou. O `CONTRIBUTING.md` tem regras para PRs feitos com IA: leia antes.

## Não levar

- Painel Feed/Retract: descartado em 2026-10-31, porque o Load e o Unload do Device já cobrem.
- Modelo `Creality K1C CFS` e troca de ordem do `T` no G-code inicial: o perfil padrão `Creality K1C 0.4 nozzle` imprimiu duas cores certo, mas nesta impressora o `START_PRINT` tem macro própria.
- Repetir conexão, leitura do objeto `box`, armazenamento e envio de G-code: já estão no `main`.

## Versão atual: v0.4.0

Publicada em 2026-11-01 como prerelease, da branch `release/k1c-cfs`, no commit `132173e634`. Um commit por melhoria, prontos para virar PRs separados. O commit `132173e634` compilou em macOS arm64, Linux e Windows. Os 68 casos de CFS e Creality passaram em macOS arm64 e no Linux. Os testes automáticos passaram no GitHub Actions em Linux e Windows, mas o app do Windows ainda não foi aberto em um PC. O clang-tidy passou no estado final.

**Seleção de cores na janela da Bambu** (`c86729264b`). Funciona: com "Use printer agents" ligado, o mapa agora chega à impressora por `colorMatch` e `multiColorPrint`. Uma impressão real com o filamento 1 no A3 e o filamento 2 no A1 usou A3, A1 e A3. Se o mapa aponta para um slot que a CFS não informa mais, a impressão falha em vez de sair na cor errada. Sem mapa para a CFS, ou com o suporte externo, o início continua por `SDCARD_PRINT_FILE`. Não testado em K2.

**Auto Refill** (`43ba5c917b`). O app mostra o estado e os grupos, e liga e desliga pela porta 9999 com `{"method":"set","params":{"boxConfig":{"autoRefill":0}}}`. O firmware mantém os outros campos. Fica só na família K1.

Troca real testada em 2026-11-01, com dois carretéis de RFID idêntico e o filamento do A1 cortado perto da bobina. A CFS marcou `filament_useup` na hora e a impressão seguiu com a sobra do tubo por cerca de 10 minutos. Ao chegar ao sensor do cabeçote, a impressora pausou, o firmware registrou `material_auto_refill: BOX_MODIFY_TN T1A -> T1B`, carregou o A2 e retomou sozinho em cerca de 2 min 20 s. Esse teste foi iniciado pelos mesmos comandos do app, direto na porta 9999, porque a janela de envio estava bloqueada para a automação.

A janela "Auto Refill" mostra o grupo de A1 e A2. Uma impressão pelo botão Send, com o Auto Refill ligado, usou A3, A1 e A3 e terminou certa. Um `key843` "rfid is error, get rfid: busy" fica guardado e pausa o início da impressão seguinte; `BOX_INFO_REFRESH` no slot resolveu.

**Slot sem material** (`c2d6bcfa6c`, `fa6d250c02`). Quando a porta 9999 deixa o slot em branco, o app lê o `same_material` do objeto `box` e o nome na biblioteca da K1C. Isso só foi testado nos testes automáticos, porque o A4 passou a ser lido normalmente: ele estava em branco porque a tag não tinha sido lida. Depois de gravar uma tag, rode o refresh do slot. Tipos terminados em `-CF` ou `-GF` ficam inteiros, o que também vale para K2, não testada.

**Lápis** (`3502663a7e`, `13280baa4c`, `184f8a86be`, `6491d273e1`). Vem do [#16628](https://github.com/OrcaSlicer/OrcaSlicer/pull/16628), de opoeta, liberado para a família K1. Grava com `modifyMaterial` e relê o slot. Com tag RFID lida, a K1C ignora a edição. O Reset relê a tag, porque a K1C não limpa o registro de verdade.

**Configurações da CFS** (`3c87bf4988`). "Insertion update" é `cAutoFeed`, "Update on startup" é `cSelfTest` e o backup é `autoRefill`, todos em `boxConfig`. Os textos que citavam bobinas Bambu Lab mudam em impressoras de outras marcas (`88f55baaed`).

**Erros da impressora** (`f1c5313a59`). As linhas `!!` do console aparecem no painel de progresso, exceto o `key61` do `SET_HOTEND_FAN`. O botão Clear apaga.

**Imagem da impressora** (`8158771635`). A janela de impressão usa a capa do perfil do fabricante, em vez da X1C.

**Perfil do slot** (`9edff51964`). Quando nenhum perfil ativado combina com a bobina, o app usa um perfil de sistema que não está ativado. O A4 vira Hyper PETG-CF ao sincronizar, sem ativar nada. Um perfil ativado do mesmo tipo continua tendo prioridade.

**Moonraker na porta 7125** (`8054f43ef4`). A porta 80 da K1C é o servidor web da Creality, sem Moonraker. Sem porta no endereço, o app tenta a 7125. Com `:7125` no endereço, a API da Creality continua indo à porta 80.

**Umidade e temperatura** (`e359f570c7`). Vêm por caixa em `boxsInfo`, na porta 9999: 29% e 26 °C no teste. Só o nível aciona uma nova leitura, então a porcentagem pode ficar alguns pontos atrás. A janela de detalhes ainda mostra "Idle" e "Left Time", que não servem para a CFS.

**Avisos da tela** (`2b0c84605d`). Moonraker não os recebe. Eles vêm no campo `err` do relatório que a porta 9999 envia ao conectar (`{"errcode":500,"key":2069}`). Uma thread consulta a cada 20 s, só na família K1, e o app mostra o número, porque o texto de cada código não está nos arquivos do Creality Print. Uma [tabela de erros da K1](https://support.dremc.com.au/support/solutions/articles/51000488100-k1-error-code) associa o 2069 a `M107 P3` no G-code, mas os quatro arquivos mais recentes da impressora não têm esse comando. Consulta testada; nenhum aviso real apareceu desde então.

**Busca na rede** (`132173e634`). Com "Use printer agents" ligado, a lista do Device nunca recebia a busca, que só existia na janela de impressora física. Agora o agente faz uma busca mDNS curta a cada minuto e adiciona em "My Device" o que encontrar, com o nome `K1C-5E67`. Um clique conecta, sem digitar IP. Testado no Linux com a K1C e sem nenhuma impressora salva. Uma impressora encontrada fica salva na lista mesmo sem ser usada. Não testado em K2.

**Troca entre cores de PLA.** Fora por enquanto, por decisão do projeto. O firmware agrupa por código de material e cor. Os caminhos são a mesma cor nas tags ou um macro na impressora com `BOX_MODIFY_TN`, que ainda precisa de teste manual.

## Sem Moonraker

Testado em 2026-11-02 com a porta 7125 bloqueada no servidor 1, na K1C rootada. A impressora não foi alterada, então isso não prova o comportamento de um firmware de fábrica.

| Função | Agentes, sem Moonraker | Modo antigo, sem Moonraker |
|---|---|---|
| Conectar | Falha, com "Failed to connect to the printer" | Test conecta |
| Achar na rede | Lista do Device não testada | Browse acha `K1C-5E67` |
| Sincronizar filamentos | Não testado | Funciona pela porta 9999, inclui o A4 |
| Enviar | Send desativado em "Synchronizing device information..." | Upload chegou à impressora, com mapa de slots |
| Câmera, temperatura, controles e arquivos | Não | Na página web da Creality, na aba Device |

"Upload and Print" não foi testado, para não aquecer a impressora sem ninguém por perto. Sem o Moonraker, a CFS completa, Load, Unload, Auto Refill, umidade e níveis não aparecem no app.

Por isso, os agentes continuam desligados por padrão, como no Orca oficial, onde nenhuma marca fora a Bambu vem com a opção ligada. Uma regra que os ligava sozinha na linha K1 foi testada e descartada, porque deixaria sem imprimir quem não tem Moonraker. Uma alternativa seria ligar só quando o Moonraker responder.

Para um teste real em modo estoque, o servidor precisa de SSH na impressora: rode `ssh-copy-id root@192.168.100.13` e digite a senha.

## Ideias menores

- Texto dos avisos da tela: hoje o app só mostra o número.
- Tirar "Idle" e "Left Time" da janela de umidade quando a caixa não seca filamento.
- Conferir se "Auto Bed Leveling" tem efeito no início por `multiColorPrint`.
- Catálogo de materiais: branch `feat/cfs-material-catalogue`, de junho. Comparar antes com o [#15137](https://github.com/OrcaSlicer/OrcaSlicer/pull/15137).
- Retração de 5 mm na troca: só com teste de impressão que comprove.
- Rodar `scripts/run_clang_tidy.sh` na `release/k1c-cfs`, que ainda não passou por ele.
- Testar na K1C o que o `v0.3.0` não testou: "Start printing", mudança de slot fora do app e os botões Print, Download e Delete do Storage.
- No teste do `v0.3.0`, um clique no refresh do slot A3 enviou `BOX_INFO_REFRESH` duas vezes, com 0,4 s de intervalo. O clique anterior enviou uma vez. Pode ter sido a ferramenta que clicou: confirmar com um clique manual.

## Hardware

- Creality K1C com a **CFS original**, não a CFS-C. Os valores medidos aqui não valem para a CFS-C.
- Em Moonraker, porta 7125. O slot A4 tem PETG-CF, mas a porta 9999 o informa em branco.

## Compilar

| Sistema | Onde | Como |
|---|---|---|
| Linux | Servidor 1 | `~/orca-builder/build.sh [branch]`, depois `~/orca-builder/test.sh` |
| Windows | Servidor 1 | `~/orca-builder/windows/build.sh [branch]` |
| macOS | MacBook ou GitHub Actions | Push em `release/*` compila todas as plataformas |

**macOS na v0.4:** o GitHub não entregou máquina para o Intel (`not acquired by Runner`), o que pulou o instalador universal e os testes de macOS. O app ARM saiu do artefato `OrcaSlicer_Mac_bundle_arm64_<commit>`, assinado ad hoc e colocado no DMG com `scripts/create_dmg.sh`. Esse artefato vem sem assinatura válida da bundle, então é preciso assinar cada Mach-O com `codesign --force --sign -`, depois o app, e conferir com `codesign --verify --deep --strict`. Sem isso, o macOS diz que o app baixado está "danificado", e um teste rodando o binário pelo terminal não mostra o problema. Esse app roda desde o macOS 11, enquanto um build local depende do alvo das dependências locais (12.0). Para tentar o Intel de novo: `gh run rerun 41341326984 --failed`.

Servidor 1: Ryzen 8845HS, 8 núcleos e 16 threads, 32 GB. Resultados em `out/`, progresso em `status`.

- **Testar telas no servidor:** `builder/gui-test/start.sh` abre o último AppImage em Docker com tela virtual Xvfb, sem mexer na sessão gráfica do servidor. Use `docker exec orca-gui xdotool ...` para clicar e `import -window root /shots/x.png` para capturar. `build-wip.sh` e `rebuild-wip.sh` compilam uma branch mais um patch ainda sem commit. Depois rode `git checkout -- .`, porque o `build.sh` precisa da árvore limpa.
- **clang-tidy nesta branch:** use `scripts/run_clang_tidy.sh -B build/tidy`. Sem o `-B`, o `-y` pode recompilar todas as dependências no worktree.
- **Tempos medidos:** Linux 36 min do zero. Windows 42 min do zero. Mudanças pequenas devem levar bem menos.
- **Linux:** usa `build_linux.sh -g` por um wrapper que limita 12 threads e 20 GB. Compila em Ubuntu 24.04, igual ao CI. Os testes exigem `LC_ALL=C.UTF-8`.
- **Windows, passo `sync`:** o `pack` apaga os JSON de perfis da cópia na VM, então o `job.cmd` usa `git checkout -f` e limpa `resources/profiles`. Sem isso, o build seguinte falha com "No vendor cache files were generated".
- **Windows:** `dockurr/windows` em KVM, Windows Server 2025 de avaliação, 16 GB e 8 jobs. Só liga durante o build. O fuso da VM precisa ser UTC, e as dependências ficam dentro do checkout.
- **Licença do Windows:** a avaliação expira, e publicar builds exige uma licença válida. No `v0.3.0`, o Windows publicado veio do GitHub.
- **macOS local:** o `wx-config` usa o SDK do Xcode e o padrão é o dos Command Line Tools. Configure com `-DCMAKE_OSX_SYSROOT=<SDK do Xcode>`. Rode o binário direto pelo terminal, porque `open` pode parar no pedido de acesso a Documentos.
- **Arquivos do `v0.3.0`:** todos vieram do GitHub Actions, não dos servidores. O AppImage do CI traz o cache de presets, e o do servidor não.

Se os servidores forem refeitos, os scripts estão na pasta `builder/` desta Wiki. Senhas e chaves não estão lá: o `.env` e o `id_ed25519` são gerados de novo.

## Materiais guardados aqui

Estes arquivos não aparecem como páginas. Para baixá-los, clone a Wiki:

```bash
git clone https://github.com/sandman21vs/OrcaSlicer-k1c-cfs.wiki.git
```

- `cfs-feed-retract-panel.patch`: painel Feed/Retract funcionando, caso mude de ideia.
- `builder/`: scripts de compilação dos servidores.
