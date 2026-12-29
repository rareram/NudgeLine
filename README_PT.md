# NudgeLine

<p align="center">
  Uma barra de linha do tempo nativa e leve na borda da tela do macOS para o Calendário e Lembretes da Apple — com entrada em 1 clique para reuniões e mascotes animados.
</p>

<p align="center">
  <a href="README.md">English</a> | <a href="README_KR.md">한국어</a> | <a href="README_JP.md">日本語</a> | <a href="README_CN.md">简体中文</a> | <a href="README_TW.md">繁體中文</a> | <a href="README_RU.md">Русский</a> | <a href="README_NL.md">Nederlands</a> | <a href="README_FR.md">Français</a> | <a href="README_DE.md">Deutsch</a> | <a href="README_ES.md">Español</a> | <a href="README_IT.md">Italiano</a> | <strong>Português</strong> | <a href="README_TR.md">Türkçe</a>
</p>

<p align="center">
  <a href="https://nudgeline.web.app/"><img src="https://img.shields.io/badge/Website-nudgeline.web.app-0A84FF.svg" alt="Website" /></a>
  <a href="https://github.com/rareram/NudgePet-Maker"><img src="https://img.shields.io/badge/Custom%20Pets-NudgePet--Maker-FF9500.svg" alt="NudgePet-Maker" /></a>
  <a href="https://github.com/rareram/NudgeLine/releases/latest"><img src="https://img.shields.io/github/v/release/rareram/NudgeLine?label=Release&color=34C759" alt="Latest Release" /></a>
  <img src="https://img.shields.io/badge/Platform-macOS%2015.0%2B%20(Sequoia)-blue.svg" alt="Platform" />
  <img src="https://img.shields.io/badge/Swift-6.0-orange.svg" alt="Swift Version" />
  <img src="https://img.shields.io/badge/Architecture-Apple%20Silicon%20%2F%20Intel-success.svg" alt="Architecture" />
  <img src="https://img.shields.io/badge/License-MIT-lightgrey.svg" alt="License" />
</p>

<p align="center">
  <img src="docs/images/preview_en.png" width="100%" alt="Barra de linha do tempo do NudgeLine na borda da tela do macOS mostrando cartão de evento do Calendário Apple, marcador de Lembretes, botão de 1 clique do Microsoft Teams e mascote animado" />
</p>

---

## Por que o NudgeLine?

Nos tempos do macOS de 32 bits, eu dependia de um pequeno utilitário chamado [PixelScheduler](https://pixelscheduler.art-mixture.com/). Quando o macOS migrou para 64 bits, ele deixou de funcionar e nada o substituiu de verdade. O NudgeLine é a minha versão moderna e nativa dessa ideia.

Ele mantém a mesma linha do tempo discreta na borda da tela e adiciona mascotes que se escondem quando o cursor se aproxima, alertas suaves antes de reuniões, um minicalendário rápido e atalhos diretos para videochamadas e Lembretes da Apple:

- **Discreto e sem atrapalhar**: uma barra fina de 1 a 10 px na borda da tela mostra o ritmo do seu dia sem precisar abrir janelas de calendário. Cliques e rolagens passam diretamente para os apps abaixo.
- **Entrada em 1 clique**: participe de chamadas em 11 plataformas (Google Meet, Zoom, Teams, FaceTime e mais), remova automaticamente links SafeLinks corporativos e abra tarefas (Notion, Slack, Things, Obsidian) em cartões limpos.
- **Avisos gentis**: receba um balão de fala compacto (ou pulso na barra) de 5 a 20 minutos antes de reuniões e lembretes. Cinco mascotes integrados (Gato tricolor, Cão Jindo, Tigre branco, Urso-negro, Sapsali) usam acessórios em 3 espaços e podem ser pausados a qualquer momento.
- **100% Nativo e Privado**: construído apenas com SwiftUI, AppKit e EventKit — sem dependências externas, cerca de 50 MB de memória e zero rastreamento ou telemetria.

<p align="center">
  <img src="docs/images/pet_hide_tail_peek.gif" width="130" height="171" title="Esconder - Cauda" alt="Esconder - Cauda" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_head_peek.gif" width="130" height="171" title="Esconder - Cabeça" alt="Esconder - Cabeça" style="margin: 0 18px;" />&nbsp;&nbsp;&nbsp;&nbsp;
  <img src="docs/images/pet_hide_squish.gif" width="130" height="171" title="Sumir - Squish" alt="Sumir - Squish" style="margin: 0 18px;" /><br>
  <em>Seu mascote se esconde atrás da borda quando o cursor se aproxima (6 animações).<br>Quer criar o seu? Monte mascotes personalizados com o <a href="https://github.com/rareram/NudgePet-Maker">NudgePet-Maker</a>.</em>
</p>

---

## Instalação e configuração

### 1. via Homebrew (Recomendado)

```bash
brew install rareram/tap/nudgeline
```

Para atualizar para a versão mais recente:
```bash
brew upgrade rareram/tap/nudgeline
```

---

### 2. Download direto (.dmg)

1. Baixe `NudgeLine.dmg` em [GitHub Releases](https://github.com/rareram/NudgeLine/releases) e arraste `NudgeLine.app` para a pasta `/Applications`.
2. As atualizações seguintes podem ser instaladas em um clique pelo ícone da barra de menus (**Buscar atualizações…**).

---

### 3. Permissões e segurança

O NudgeLine é assinado com um certificado Apple Developer ID e notarizado pela Apple. Na primeira execução, o macOS solicita apenas as permissões padrão do sistema:

1. **Distribuição assinada e notarizada**:
   - As versões oficiais `.dmg` são assinadas com Apple Developer ID e notarizadas pela Apple; você pode abrir `NudgeLine.app` diretamente em `/Applications` sem contornar o Gatekeeper.
2. **Acesso a Calendário e Lembretes (TCC)**:
   - Quando solicitado, conceda acesso a **Calendário** e **Lembretes** para exibir sua agenda.
   - Gerencie essas permissões a qualquer momento em **Ajustes do Sistema > Privacidade e Segurança > Calendário / Lembretes**.
3. **Permissão Apple Events**:
   - Ao clicar em um evento para abrir o Calendário da Apple naquela data específica, o macOS pode solicitar permissão Apple Events.
4. **Garantia de zero telemetria**:
   - O NudgeLine não possui **nenhuma análise, rastreamento ou telemetria de rede**. Tudo é processado localmente na memória do seu Mac. Leia a [Política de Privacidade](PRIVACY.md).

---

## Recursos principais

### 1. Barra de linha do tempo na borda da tela
- **Posicionamento flexível**: fixe a barra na borda esquerda, direita ou inferior da tela.
- **Múltiplas telas**: exiba apenas na tela principal ou espelhe em todos os monitores conectados.
- **Ocultação automática em tela cheia**: oculta-se automaticamente durante vídeos e apresentações em tela cheia (incluindo MacBooks com notch) e, opcionalmente, durante o compartilhamento de tela.
- **Largura ajustável**: de 1 px a 10 px, com expansão suave ao passar o mouse.
- **Eventos passados atenuados** e **transição suave** para compromissos simultâneos.
- **Indicadores de hora**: Triângulo, Cúpula, Bloco ou Anel com brilho neon opcional.

### 2. Popovers interativos e Minicalendário
- **Cartões de ação**: passe o mouse sobre qualquer bloco para ver título, horário, local, notas limpas e botão de entrada em 1 clique.
- **Minicalendário e navegação por teclado**: navegue com as setas (`←/→/↑/↓`, `T` para hoje, `Enter` para confirmar, `⌘+Enter` para abrir o Calendário, `Esc` para cancelar) para pré-visualizar qualquer dia na barra.

### 3. Mascotes animados e acessórios em 3 espaços
- **5 mascotes integrados**: Gato tricolor, Cão Jindo, Tigre branco, Urso-negro e Sapsali (animações 3D de 16 quadros).
- **Acessórios em 3 espaços**: combine acessórios de cabeça (Gorro de Natal, Gat coreano, Patinho, Boneco de neve), rosto (Óculos escuros, Óculos espiral) e pata (bandeiras do mundo todo e flores/coração). No modo **Auto**, usa automaticamente itens sazonais e bandeiras em feriados nacionais.
- **Balões de fala e 6 animações de ocultação**: alertas 5–20 min antes, modo pausa (Snooze) e pets personalizados compartilháveis em arquivo único `.nudgepet` (até 120 quadros dentro do limite de 30 MB decodificados, verificação de segurança local em 5 etapas, ajuste de X/Y/ângulo).

> **Crie seu próprio mascote com o [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)**
> Você não precisa se limitar aos 5 mascotes integrados. O repositório complementar open-source oficial **[NudgePet-Maker](https://github.com/rareram/NudgePet-Maker)** traz uma skill de agente de IA e um empacotador para transformar seu animal de estimação ou personagem original em um arquivo `.nudgepet` pronto para importar e compartilhar em minutos.

### 4. Lembretes da Apple na linha do tempo
- **Marcadores exatos**: exibe lembretes com horário diretamente na barra em símbolos SF ou petiscos do mascote, com checklist interativo no popover.

---

## Integrações suportadas

- **11 plataformas de vídeo**: Google Meet, Zoom, Microsoft Teams, Apple FaceTime, Cisco Webex, Amazon Chime, Discord, Lark, Whereby, Jitsi Meet, Naver Whale ON (com remoção automática de SafeLinks).
- **10 apps de produtividade + Web**: Notion, Slack, Things 3, Obsidian, Bear, Linear, Figma, Apple Mail, Apple Notas e Apple Lembretes, com filtro de segurança em 3 níveis.
- **Mapas**: Mapas da Apple, Google Maps, OpenStreetMap (e Naver Map / Kakao Map em coreano).

---

## Atalhos, Filtros de Foco e Barra de Menus

- **Guia inicial em 3 passos**, **Filtros de Foco do macOS**, **Atalhos globais**, **URL Scheme (`nudgeline://`)** e **Atalhos da Apple (AppIntents)** para atualizar agenda, alternar ou pausar o mascote, abrir o minicalendário e trocar de mascote.

---

## Requisitos e compilação

- macOS 15.0+ (Sequoia) · Apple Silicon ou Intel Mac

```bash
git clone https://github.com/rareram/NudgeLine.git
cd NudgeLine
./scripts/build_app.sh --release
open "build/NudgeLine.app"
```

### Testes unitários (83 testes em 12 suítes)
```bash
./scripts/run_tests.sh
```

---

## Idiomas suportados

O NudgeLine oferece suporte nativo a **13 idiomas** seguindo o macOS HIG:
- **Padrão do sistema**
- **English**, **한국어**, **日本語**, **简体中文**, **繁體中文**, **Русский**, **Nederlands**, **Français**, **Deutsch**, **Español**, **Italiano**, **Português**, **Türkçe**

Altere o idioma a qualquer momento em **Ajustes > Geral > Idioma**.

---

## Perguntas frequentes (FAQ)

**Funciona com Google Calendar, Outlook ou iCloud?**
Sim. O NudgeLine lê diretamente do Calendário do macOS (EventKit), então qualquer conta iCloud, Google, Outlook ou Exchange conectada nos Ajustes do Sistema aparece automaticamente.

**Atrapalha vídeos em tela cheia ou compartilhamento de tela?**
Não. Cliques fora da barra passam direto para seus apps, e o NudgeLine se oculta automaticamente em tela cheia e durante compartilhamento de tela.

**Algum dado da minha agenda sai do Mac?**
Nunca. Todos os eventos e lembretes permanecem estritamente na memória local do seu Mac, sem rastreamento. Veja [PRIVACY.md](PRIVACY.md).

**Posso criar um mascote personalizado do meu pet ou personagem?**
Sim. Use o toolkit open-source oficial [NudgePet-Maker](https://github.com/rareram/NudgePet-Maker), que inclui uma skill de agente de IA e empacotador para criar e compartilhar arquivos `.nudgepet` sem montagem manual.

---

## Créditos e Licença

- Inspirado no conceito do PixelScheduler (2014–2015) por Andreas Katzian & ARTMIXTURE.
- Licença: [MIT License](LICENSE).
- Copyright: (c) 2026 rareram. Todos os direitos reservados.
