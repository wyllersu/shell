# Menu de sessao na tela de bloqueio (Caelestia/Quickshell)

Documentacao tecnica do overlay que replica o menu de sessao do Caelestia
sobre a tela de bloqueio, aberto por gesto de arrastar na borda direita.

## 1. Arquitetura

```
LockSurface.qml
  background  (wallpaper/screencopy, blur)
  lockContent (icone de bloqueio, rotation 180, scale 0)
  SessionControlsOverlay { id: sessionControlsOverlay
      anchors.fill: parent     -- sibling de lockContent
      dryRun: false            -- modo real publicado
  }
```

- modules/lock/LockSurface.qml: SessionControlsOverlay e IRMÃO de
  lockContent (não filho), anchors.fill: parent, dryRun: false.
- modules/lock/SessionControlsOverlay.qml (v2.2.1): raiz SEMPRE visível,
  focus: false, atalhos Meta+Alt+C (abre/fecha) e Escape (fecha).
- Tokens/componentes do menu real: Tokens, Colours, Config, Paths,
  StyledRect, IconButton, AnimatedImage, SessionManager.

## 2. Fluxo do gesto (arrastar da borda direita)

1. MouseArea edgeStrip (z abaixo do painel): faixa fina
   Config.border.minThickness (2px) na borda direita; só ativa quando o
   menu esta FECHADO.
2. onPressed guarda mouse.x; onPositionChanged usa mouse.x/mouse.y;
   abertura: mouse.y dentro do painel (top - rounding ... top + height +
   rounding) E dx < -Config.session.dragThreshold;
   fechamento: mouse.x - dragStartX > Config.session.dragThreshold.
3. MouseArea outside: clique-fora fecha; arrasto para a direita acima do
   limiar fecha.
4. panelWrapper (panelBg + menu) desliza com o padrão do Wrapper.qml
   (offsetScale, Behavior on offsetScale { Anim {} }, margem direita).
5. SessionButton (irmão de menu): onClicked exec(), focus: false.

## 3. Botões e comandos reais

| Item | Comando efetivo | Arquivo de referencia |
|---|---|---|
| Desligar (shutdown) | commands.shutdown -> poweroff (acao "Shutdown" do launcher) | Content.qml:44-47 / shell.json:114-121 |
| GIF | AnimatedImage (condition Config.paths.sessionGif) | Content.qml:56-63 |
| Hibernar | commands.hibernate (requer swap em disco) | Content.qml:73 |
| Gamescope | /home/home/.local/bin/enter-gamescope | Content.qml:99 |
| Reboot | commands.reboot | Content.qml:99 |
| Logout | commands.logout (sai da sessao, SEM desligar) | Content.qml:24-30 |

Observacoes:
- Desligar (shutdown) nao e logout: o botao esquerdo e shutdown, que
  via shell.json aciona poweroff (acao "Shutdown"). logout e so a saida
  da sessao.
- SessionManager.exec() (plugin src/Caelestia/Services/sessionmanager.cpp)
  usa D-Bus logind (PowerOff/Reboot); poweroff/reboot pedem polkit.
- Em dryrun (bancada) apenas notify-send DRY-RUN.

## 4. dryRun (fail-safe)

NO REPOSITORIO o overlay tem dryRun: false (modo real). O dry-run e
exclusivamente recurso da BANCADA: instancias com dryRun: true em
/tmp/lockmenu-bench-v2, onde os botoes enviam apenas
notify-send "DRY-RUN <command>".

## 5. Recuperacao do Hyprland

- allow_session_lock_restore: opcao PROPOSTA em config/misc.lua via
  hl.config({ misc = { allow_session_lock_restore = true } }); NUNCA
  aplicada ao codigo do repositorio (nao existe no bifurca atual). O
  comando de emergencia no TTY seria `hyprctl --instance 0 'eval ...'`,
  a ser registrado no momento da aplicacao.
- Restauracao: hyprctl --instance 0 'eval ...' + caelestia shell --restart.

## 6. Instalacao e testes

cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
  -DCMAKE_INSTALL_PREFIX=$HOME/.config/quickshell/caelestia
  -DINSTALLQSCONFDIR=$HOME/.config/quickshell/caelestia
cmake --build build && cmake --install build
caelestia shell --restart
Teste: arrastar borda direita; Meta+Alt+C, Escape, clique-fora; cada
botao emita DRY-RUN e NUNCA comandos reais fora da bancada.

## 7. Limites de Hibernar nesta maquina

logind responde CanHibernate: no - unico swap e /dev/zram0 (16MB, memoria,
nao disco); resume 0:0. O botao Hibernar deve ser considerado NAO
funcional ate haver swap em disco. real_off.sh do bench restaura
LockSurface.qml original (hash d0251d77...) sem apagar arquivos.
