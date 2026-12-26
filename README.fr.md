# Paste It

[English](README.md) | [简体中文](README.zh-CN.md) | [繁體中文](README.zh-TW.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | **Français** | [Deutsch](README.de.md) | [Español](README.es.md) | [Polski](README.pl.md) | [Русский](README.ru.md)

Un gestionnaire de presse-papiers local pour macOS — historique visuel, recherche rapide (y compris dans le texte de vos captures d’écran) et ergonomie native qui sait se faire oublier.

**Site web :** [paste-it.app](https://paste-it.app)

<a href="https://www.opensourcealternatives.to"><img src="https://www.opensourcealternatives.to/badge-osa.svg" alt="As seen on Open Source Alternatives"></a>

![Panneau d’historique Paste It](docs/screenshots/paste-it-history-panel-fr.png)

## Fonctionnalités

- Historique visuel de tout ce que vous copiez
- Recherche de texte — y compris les mots présents dans les captures d’écran et images
- Aperçu rapide, retouche à la volée, puis collage
- Épinglage des éléments importants (et classement par dossiers)
- Paste Stack pour coller plusieurs extraits à la suite, dans l’ordre

## Installation

### Homebrew

```sh
brew install --cask yipeng-git/tap/paste-it
```

### Téléchargement direct (.dmg)

1. Téléchargez la dernière version sur [paste-it.app](https://paste-it.app) ou sur [GitHub Releases](https://github.com/yipeng-git/paste-it/releases/latest).
2. Ouvrez le fichier `.dmg` (ou décompressez l’archive) et glissez **Paste It** dans **Applications**.
3. Lancez l’app depuis Applications. Elle reste discrètement dans la barre des menus.
4. Pour coller en une touche dans vos autres apps, autorisez l’**Accessibilité** lorsque macOS vous le demande (Réglages Système → Confidentialité et sécurité → Accessibilité).

Nécessite macOS 14 ou ultérieur. Par défaut, les versions officielles vérifient les mises à jour toutes les six heures et les téléchargent en arrière-plan, puis vous proposent aussitôt d’installer et relancer l’app, ou d’attendre que vous la quittiez. Vous pouvez modifier ces réglages dans **Réglages → À propos** ; vos préférences existantes sont conservées.

## Utilisation

1. Copiez comme d’habitude — Paste It enregistre l’historique en local.
2. Appuyez sur **⇧⌘V** (ou cliquez sur l’icône dans la barre des menus) pour ouvrir le panneau.
3. Commencez directement à taper (ou appuyez sur **⌘F**) pour chercher, ou filtrez par type, date ou app source. Sélectionnez une carte, puis appuyez sur **Entrée**, double-cliquez ou utilisez **⌘1…9** pour déclencher l’action principale (voir ci-dessous).
4. Appuyez sur **Espace** pour afficher un aperçu au-dessus de l’historique. Cliquez sur le texte pour le modifier ; sur une image, vous consultez le texte reconnu par OCR, et sur un lien, un aperçu de la page.
5. Épinglez les éléments à garder sous la main, ou rangez-les dans un dossier personnalisé (jusqu’à trois dossiers).

L’OCR des images tourne en arrière-plan et détecte automatiquement la langue via macOS Vision. Les langues reconnues dépendent des modèles installés sur votre Mac, sans réglage manuel nécessaire. Les images existantes gardent le texte déjà reconnu ; ouvrez l’aperçu d’une image et cliquez sur **Re-run** pour relancer l’analyse. La détection automatique peut parfois se tromper sur des textes courts ou multilingues ; les petits caractères et symboles peuvent aussi demander une petite retouche manuelle.

### Autres raccourcis

| Raccourci | Action |
|-----------|--------|
| **⇧⌘V** | Ouvrir / fermer l’historique |
| **← / →** | Sélectionner l’élément précédent / suivant hors champ texte |
| **⌘1…9** | Action principale sur la carte correspondante |
| **Entrée** | Action principale sur la sélection |
| **⇧Entrée** | Coller en texte brut |
| **Espace** | Aperçu |
| **⌘E** | Modifier l’élément sélectionné |
| **⇧⌘C** | Ouvrir Paste Stack |
| **⌃⌘V** | Coller une fois le presse-papiers actuel en texte brut |
| **⇧⌘T** | Suspendre / reprendre la capture (depuis le menu) |

**Paste Stack :** appuyez sur **⇧⌘C**, copiez plusieurs éléments à la suite dans la file, puis faites **⌘V** dans l’app cible pour les coller un par un. L’ordre (du plus ancien au plus récent, ou l’inverse) se règle dans **Réglages → Pile et dossiers**.

**Sélection multiple :** faites **⌘**-clic sur plusieurs cartes, puis appuyez sur **Entrée** en mode Collage direct pour tout coller dans l’ordre affiché. **⇧Entrée** les colle en texte brut quel que soit le mode choisi.

Un simple clic sélectionne une carte sans toucher au presse-papiers. **⌘C** ou le bouton Copier copie un élément tout en laissant le panneau ouvert. **Réglages → Général → Action principale de l’historique** propose **Collage direct** et **Copier uniquement** : le double-clic, **Entrée** et **⌘1…9** suivent tous ce choix. Le collage direct est activé par défaut (nouvelles installations comme mises à jour), mais un choix explicite de « Copier uniquement » reste respecté. **⇧Entrée** demande toujours un collage en texte brut.

Le collage direct requiert l’autorisation Accessibilité. Sans elle, un élément seul est tout de même copié et une fenêtre vous explique comment revenir à votre app et appuyer sur **⌘V**. Si l’écriture échoue, votre sélection est conservée avec un bouton **Réessayer**. Faire **⌘C** sur une sélection multiple vous invite à ne choisir qu’un élément au lieu de copier silencieusement le premier.

**Retrait et annulation :** **Retirer de l’historique** laisse intacts les éléments enregistrés dans les épinglés ou dans vos dossiers. **Désépingler** et **Retirer du dossier** n’agissent qu’à cet endroit. **Menu → Annuler le retrait / ⌘Z** restaure les retraits récents pendant **30 secondes**, jusqu’à 20 opérations au cours de la session, en protégeant les pièces jointes tant que l’annulation reste possible. **Supprimer partout** demande une confirmation et est irréversible. Les nettoyages groupés et la réduction de la durée de conservation affichent d’abord le nombre d’éléments concernés, en indiquant clairement si les éléments enregistrés sont inclus ou non. Confirmer un nettoyage groupé met fin à l’annulation des retraits précédents.

Un retrait ordinaire affiche une **notification de 3 secondes avec Annuler** ; le survol met le compte à rebours en pause, puis le temps restant reprend dès que le pointeur s’éloigne. Elle flotte centrée 12 points au-dessus du panneau sans en modifier la mise en page ni voler le focus clavier. Elle adopte le Liquid Glass natif sur macOS 26+ et le matériau système standard sur les versions antérieures : forme pilule pour les messages courts, rectangle arrondi sur deux lignes pour les messages plus longs. Le bouton Annuler se met en évidence au survol et réagit au clic, sans ajouter d’ombre de fenêtre superflue. Une fois la notification disparue, le menu et **⌘Z** restent utilisables jusqu’à la fin des 30 secondes. Les actions de dossier mentionnent leur nom, par exemple **Retirer de « Travail »**. **Supprimer partout…** ouvre la confirmation de suppression définitive.

Les réglages reposent sur une barre latérale native toujours visible (sans bouton pour la replier), organisée en six sections et ouverte sur **Général**. Comme dans Réglages Système, elle s’étend jusque dans la barre de titre avec des lignes compactes et des icônes colorées ; les infos de version et guides interactifs se trouvent dans **À propos**. **Général** regroupe le démarrage et les cartes visuelles pour l’**Action principale de l’historique**, sans rappel Accessibilité tant que Collage direct n’est pas choisi sans autorisation. **Raccourcis** permet de personnaliser les trois raccourcis globaux (**⇧⌘V**, **⇧⌘C**, **⌃⌘V**) avec des touches en direct et la réinitialisation par défaut. **Historique et stockage** regroupe l’occupation disque en temps réel (pièces jointes et base), les paliers de quota, la capture, la durée et la limite de conservation, le nettoyage et l’intervalle d’interrogation sous **Avancé**. **Pile et dossiers** réunit les cartes visuelles FIFO/LIFO, un aperçu en direct des onglets de l’historique et la gestion des dossiers. **Confidentialité et intégrations** rassemble l’état des autorisations, la capture du presse-papiers universel (Handoff), les apps ignorées, le serveur MCP local et les statistiques anonymes. La barre latérale utilise le Liquid Glass natif sur macOS 26 et l’apparence système standard sur les versions précédentes. La taille et la position de la fenêtre sont mémorisées.

## Confidentialité

Votre historique reste sur ce Mac — aucun compte, aucune synchronisation cloud. Les copies d’iPhone et d’iPad à proximité transmises via le presse-papiers universel macOS (Handoff) sont capturées par défaut et désactivables dans **Réglages → Confidentialité et intégrations**. Les gestionnaires de mots de passe et autres types de presse-papiers protégés sont ignorés par défaut. Vous pouvez mettre la capture en pause, exclure certaines apps et limiter la durée de conservation dans les Réglages.

Les statistiques anonymes facultatives (activées dans les versions officielles) ne contiennent **jamais** le contenu du presse-papiers, les textes OCR, les chemins de fichiers ni vos recherches. Désactivables à tout moment dans **Réglages → Confidentialité et intégrations**. Détails : [`docs/analytics.md`](docs/analytics.md).

## Pour les agents (facultatif)

[![Paste It MCP server](https://glama.ai/mcp/servers/yipeng-git/paste-it/badges/score.svg)](https://glama.ai/mcp/servers/yipeng-git/paste-it)

Paste It peut exposer un serveur [MCP](https://modelcontextprotocol.io) local afin que vos agents puissent lire et rechercher dans l’historique. **Désactivé par défaut** — activez **MCP** dans **Réglages → Confidentialité et intégrations** ou depuis la barre des menus lorsque l’app tourne (`http://127.0.0.1:17321/mcp`). Configuration et outils : [`docs/mcp.md`](docs/mcp.md). Vous pouvez aussi consulter le schéma des outils et la note qualité sur [Glama](https://glama.ai/mcp/servers/yipeng-git/paste-it) ou tester un point de terminaison local actif avec [MCP Inspector](https://glama.ai/mcp/inspector).

## Compiler depuis les sources

Pour les contributeurs :

```sh
swift run PasteIt
# ou
./scripts/run-app.sh
```

Nécessite Xcode / Swift 6.2. Empaquetage et signature : [`docs/mac-packaging.md`](docs/mac-packaging.md). Mécanisme de mise à jour : [`docs/mac-updates.md`](docs/mac-updates.md).

## Licence

[Licence MIT](LICENSE) — libre d’utilisation (personnelle et commerciale), de modification et de redistribution, à condition de conserver les mentions de copyright et de licence.

Les dépendances tierces restent soumises à leurs licences respectives.
