# Changelog

Todas as mudanças relevantes do **Chuva de Contas** ficam registradas aqui.

O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/)
e o projeto usa [Versionamento Semântico](https://semver.org/lang/pt-BR/).
A versão do jogo fica em `config.VERSION`, no `src/config.lua`.

## [Não lançado]

## [1.1.0] - 2026-10-02

### Modos de jogo

- O JOGAR do menu abre a escolha de modo, e cada modo tem o próprio recorde:
  - **Clássico**: o jogo de antes.
  - **Zen**: sem vidas, sem chefe e com contas lentas. A partida acaba saindo
    pela pausa.
  - **Insane**: 1 vida, todas as operações desde o início com números maiores,
    contas bem mais rápidas e frequentes. Pontos em dobro.
  - **Custom**: o jogador escolhe operações, vidas, velocidade, nível inicial,
    contas especiais e o destaque das contas que batem com o que foi digitado.
    As escolhas ficam salvas; esse modo não guarda recorde.
- Na partida, uma etiqueta no alto mostra o modo, e o fim de jogo mostra o
  recorde do modo jogado.
- A divisão agora aparece como `÷` (antes `:`), o símbolo que as crianças
  conhecem dos primeiros anos da escola.
- Errar a resposta (digitar algo que não bate com nenhuma conta) zera o combo
  em todos os modos; no Zen a caixa treme de leve. Só o Custom pode manter o
  combo, com a opção "MANTER COMBO" (desligada por padrão).
- Zen (e Custom com vidas infinitas): na pausa, o MENU vira ENCERRAR, que mostra
  o resultado na tela "FIM DO TREINO" e conta o recorde.
- A tela de fim de jogo ganhou o botão MENU (tecla M) para voltar ao menu
  sem precisar jogar de novo.
- Botão de som no canto do menu e da pausa (tecla S), com 3 estados: música e
  efeitos, só efeitos e sem som. A escolha fica salva.
- O fim de jogo mostra as contas que caíram no chão (as 5 mais recentes, sem
  repetir) com a resposta certa em destaque, para quem está aprendendo ver
  onde errou.
- Custom: nova linha TABUADAS, com fichas de 1 a 10 para escolher quais
  tabuadas treinar (valem para x e ÷; ex.: só a do 7 gera 7 x 4, 3 x 7, 56 ÷ 7).

### Jogo

- A resposta vai sozinha: a conta estoura assim que o número digitado bate,
  sem precisar de ENTER/OK. Se a resposta ainda puder crescer (ex.: "1" com
  um 12 na tela), o jogo espera um instante por mais um dígito. Dígitos que
  não levam a nenhuma conta na tela contam como erro na hora. ENTER/OK
  continuam funcionando para confirmar na hora.
- Uma barrinha na caixa de resposta mostra a espera pelo dígito a mais.
- A caixa de resposta pisca verde ao acertar (e continua vermelha ao errar).
- Celular: o teclado na tela agora tem só os dígitos, no estilo de celular
  (0 no meio da última fileira), sem OK e sem apagar.
- PC: a dica ao lado da caixa some depois do primeiro acerto.

### Visual

- Feitiço com rastro brilhante e faíscas; a conta acertada fica congelada e
  piscando branco até ele chegar.
- Explosão nova: clarão, onda de choque, faíscas e pedaços da conta girando.
  O chefe e o poder explodem maior. A tela dá uma tremidinha a cada acerto.
- Mago animado: respira parado, a varinha cintila, e ao lançar aparecem um
  círculo mágico nos pés, uma aura e um brilho na ponta da varinha.
- Os pontos ("+10") entram com um "pop" e a caixa de resposta pula ao acertar.
- Aviso "NIVEL N!" ao subir de nível.
- Ao perder vida o coração incha, treme e estoura em pedacinhos, e sobe
  poeira onde a conta bateu no chão.
- A demonstração do menu usa os mesmos efeitos.

### Alterado

- Código reorganizado em telas (`states/`) com um gerenciador de estados, no
  lugar de um `game.state` checado em todo lugar. O desenho, que ficava todo
  no `src/draw.lua`, foi dividido entre as telas, o HUD e as entidades
  (`src/entities/`). O jogo continua igual.
- Versão e plataforma agora ficam em `src/config.lua`, sem variáveis globais.
- `problems.lua` foi para `src/` e a fonte foi para `assets/fonts/`.
- `conf.lua` fixa o LÖVE 11.5 e desliga os módulos que o jogo não usa
  (joystick, física e vídeo).

## [1.0.1] - 2026-09-29

### Adicionado

- Página no itch.io: <https://npbandeira.itch.io/chuva-de-contas>, com versão
  para jogar no navegador.

- Arquivo `LICENSE`: o projeto é de Nicolas Pantoja, com todos os direitos
  reservados. O material de terceiros continua sob as licenças dele.
- Versão para navegador (HTML5) e pacotes para Windows, macOS e Linux,
  gerados por `scripts/build_itch.sh` para publicar no itch.io. Os pacotes
  também ficam anexados na release do GitHub.

### Corrigido

- Versão web travava ao abrir pela primeira vez, na leitura do recorde.
- Na versão web, a dica "ESC para sair" não aparece mais e o ESC não
  encerra o jogo.

## [1.0.0] - 2026-09-29

Primeira versão pública.

### Jogo

- Contas de `+`, `-`, `x` e `:` caem do céu; digite a resposta para destruir a
  conta antes que ela toque o chão.
- 3 vidas: cada conta que chega ao chão custa uma vida e mostra a resposta certa.
- Dificuldade progressiva: a cada 10 acertos as contas caem mais rápido e novas
  operações são liberadas (`x` a partir do nível 2, `:` a partir do nível 3).
- Mago que lança um feitiço em direção à conta resolvida, com partículas na
  explosão.
- **Combo** por acertos seguidos: vale pontos extras e, a cada 5 acertos, rende
  uma comemoração com efeito na tela, tremida e som.
- Contas especiais:
  - **Blindada**: moldura de aço, precisa de 2 acertos. No primeiro, o escudo
    quebra em estilhaços e a conta racha. Um aviso explica na primeira vez que
    aparece.
  - **Poder**: estoura todas as outras contas da tela de uma vez.
  - **Chefe**: aparece a cada 3 níveis, com chifres, aura pulsante e aviso na
    tela; precisa de 3 acertos.
- Escudinhos acima das contas especiais mostram quantos acertos ainda faltam.
- Recorde de pontos salvo entre partidas.

### Telas e interface

- Tela inicial animada: título letra por letra, contas caindo ao fundo com o
  mago estourando algumas, botão **JOGAR** e placa de recorde.
- Contador de acertos grande e translúcido no fundo durante a partida.
- Indicador de combo ao lado da caixa de resposta, com cor que muda conforme o
  combo cresce.
- **Pausa** com as opções continuar, reiniciar e voltar ao menu, e contagem
  "3, 2, 1" ao voltar. A partida também pausa sozinha quando o jogo perde o foco
  (outra janela ou app em segundo plano).
- Tela de **créditos** com rolagem automática.
- Transição animada entre as telas.
- Tela de fim de jogo com pontos, acertos e aviso de novo recorde.

### Som

- Trilha chiptune original, gerada por código e tocando em loop.
- Efeitos sonoros para acerto, erro, vida perdida, combo, golpe em escudo e
  explosão. A música fica mais baixa durante a pausa.

### Plataformas

- **PC** (Windows, macOS, Linux via LÖVE 11.5): teclado físico. Esc ou P pausa,
  C abre os créditos.
- **Android**: layout em retrato com teclado numérico na tela. O botão `||`
  pausa, e o botão Voltar do Android funciona como Esc. Para testar o layout de
  celular no PC, use `love . --mobile`.

### Licenças

- Créditos completos de fonte, sons, imagens e bibliotecas em
  `assets/CREDITS.txt`.
- Textos das licenças do LÖVE e das bibliotecas de terceiros, e da fonte
  Press Start 2P (SIL OFL 1.1), em `assets/licenses/`.

[Não lançado]: https://github.com/npbandeira/chuva-de-contas/compare/v1.0.1...HEAD
[1.0.1]: https://github.com/npbandeira/chuva-de-contas/releases/tag/v1.0.1
[1.0.0]: https://github.com/npbandeira/chuva-de-contas/releases/tag/v1.0.0
