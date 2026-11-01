# OrcaSlicer K1C + CFS: estado do projeto

Notas do fork. Esta Wiki é um repositório separado do código, então nada daqui entra em PR para o OrcaSlicer. Atualizada em 2026-11-01.

## Onde está cada coisa

- **Tudo junto:** branch [`release/k1c-cfs`](https://github.com/sandman21vs/OrcaSlicer-k1c-cfs/tree/release/k1c-cfs). Cada commit é uma melhoria, pronta para virar PR.
- **Releases:** [página de releases](https://github.com/sandman21vs/OrcaSlicer-k1c-cfs/releases). O mais recente é o `v0.3.0-k1c-cfs`.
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

Cada PR parte de um `main` novo. Use `git cherry-pick` do commit e resolva o que mudou. O `CONTRIBUTING.md` tem regras para PRs feitos com IA: leia antes.

## Não levar

- Painel Feed/Retract: descartado em 2026-10-31, porque o Load e o Unload do Device já cobrem.
- Modelo `Creality K1C CFS` e troca de ordem do `T` no G-code inicial: o perfil padrão `Creality K1C 0.4 nozzle` imprimiu duas cores certo, mas nesta impressora o `START_PRINT` tem macro própria.
- Repetir conexão, leitura do objeto `box`, armazenamento e envio de G-code: já estão no `main`.

## Próxima versão: v0.4.0

Branch separada com as duas coisas abaixo.

**Seleção de cores na janela da Bambu.** Com "Use printer agents" ligado, `CrealityPrintAgent` não sobrescreve `print_uploaded_file`, então `params.ams_mapping` é ignorado. Só a Qidi usa isso hoje. Reaproveitar `CrealityPrint::start_print_commands` (`colorMatch` e `multiColorPrint`). Precisa de um teste real em duas cores.

**Auto Refill.** A K1C já tem isso ligado (`boxConfig.autoRefill` na porta 9999, `auto_refill`, `same_material` e `filament_useup` no objeto `box`). O app tem a interface, mas `is_support_filament_backup` fica falso em agentes Moonraker. A escrita em `boxConfig` nunca foi testada. O `same_material` agrupa por código de material e cor. Teste com dois carretéis de RFID idêntico e pouco filamento.

## Ideias menores

- Slot com material em branco: a porta 9999 não informa, mas o objeto `box` do Moonraker sabe (`material_type`, `color_value`). Juntar as duas fontes.
- Mostrar a umidade da CFS, hoje oculta.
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

Servidor 1: Ryzen 8845HS, 8 núcleos e 16 threads, 32 GB. Resultados em `out/`, progresso em `status`.

- **Tempos medidos:** Linux 36 min do zero. Windows 42 min do zero. Mudanças pequenas devem levar bem menos.
- **Linux:** usa `build_linux.sh -g` por um wrapper que limita 12 threads e 20 GB. Compila em Ubuntu 24.04, igual ao CI. Os testes exigem `LC_ALL=C.UTF-8`.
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
