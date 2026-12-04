# CHANGELOG

## Unreleased

### Feature: menu de sessão na tela de bloqueio do Caelestia

Sobreposição replicada do menu de sessão do Caelestia sobre a tela de
bloqueio, aberta por gesto de arrastar na borda direita e acessada via
`Meta+Alt+C` / `Escape` / clique-fora:

- Menu com os mesmos botões do real: **Desligar, GIF, Hibernar, Gamescope,
  Reboot** (sem Sair), GIF entre Desligar e Hibernar.
- Visual idêntico ao real (Corours/Colours/Tokens); entrada com
  `Behavior on offsetScale { Anim {} }` (Wrapper.qml).
- dryRun fail-safe nas bancadas; overlay publicado `dryRun: false`.
- V2.2.1: geometria do panelWrapper, parâmetros formais mouse, edgeStrip e
  restabelecimento do arrasto; arquivo renomeado (sem "." no tipo).

> Nota de consistência: esta é a unica entrada de mudança publicada.
> Correcoes anteriores (v2.2.2/v2.2.3) foram refeitas na Fase 6B.
