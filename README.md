# bot-lolidle-nim ⚡

LoL Idle (Runeterra) Native Multi-Bot reescrito em **Nim 2.2** com 100% de paridade com Go e Rust.

## Recursos
- **Runeterra Arena Walk:** Patrulhamento contínuo em órbita com cálculo trigonométrico FNV-1a.
- **Roteamento Dinâmico de Zonas:** Transição automática de rotas por nível do personagem.
- **Pacing Orgânico & Jitter:** Delays humanos aleatórios ($\pm 20\%$) em todas as ações.
- **Telemetria HTTP na Porta 3005:** Endpoint `/api/status` e Web Dashboard.

## Compilação Cruzada (Linux x86_64 via Zig)
```powershell
nim c --os:linux --cpu:amd64 --gcc.exe:zigcc-linux-gnu.bat --gcc.linkerexe:zigcc-linux-gnu.bat -d:ssl -d:release -o:bot-lolidle-linux-nim main.nim
```

## Mini IA especialista neste programa

Este programa tem uma mini IA dentro dele (`mini_ia.nim`), especialista somente nele: nao conversa, nao sabe do mundo e nao muda nenhuma regra do programa. Ela le medidas internas e ajusta o cooldown base do circuit breaker do save (dobra ate o teto de 3600 s segue como estava), dentro do limite 300..1800 s (padrao 900 sem dados, comportamento atual preservado). Pesos ternarios -1/0/+1 (1,58 bit, empacotados 5 por byte), inferencia por soma/subtracao e aprendizado com o resultado do ajuste (`registrarResultado`). Teste: `nim c --mm:orc -d:release -r testar_mini_ia.nim`.

Log persistente da mini IA: cada aprendizado (`registrarResultado`) anexa uma linha legivel em `mini_ia.log` no diretorio de trabalho, no formato `ts=<epoch> entradas=<csv normalizado> ajuste=<saida> resultado=bom|ruim pesos=<hex ternario> sombra=<csv>`, sem segredo nem dado de conta. Ao iniciar, ela rele a ultima linha valida e retoma pesos e sombra, entao nao perde o que coletou ao reiniciar; apagar `mini_ia.log` zera o aprendizado. O caminho e parametrizavel em `novaMiniIaLolIdle(caminho)` e `""` desliga o log.
