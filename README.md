<h1 align="center">Vitrine</h1>

<p align="center">Spotify, version verre. Une édition modifiée de <a href="https://github.com/My-Name-Is-Jeff/vitrine">Vitrine</a>.</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-000000?style=for-the-badge&logo=ios&logoColor=white" alt="iOS">
  <img src="https://img.shields.io/badge/Spotify-9.2.10-1ED760?style=for-the-badge&logo=spotify&logoColor=white" alt="Spotify 9.2.10">
  <img src="https://img.shields.io/badge/9.1.90-supported-555555?style=for-the-badge&logo=spotify&logoColor=white" alt="Spotify 9.1.90 supported">
  <img src="https://img.shields.io/badge/9.2.0%20%7C%209.2.2%20%7C%209.2.4%20%7C%209.2.6-likely%20works-555555?style=for-the-badge&logo=spotify&logoColor=white" alt="Spotify 9.2.0, 9.2.2, 9.2.4 and 9.2.6 likely work">
  <img src="https://img.shields.io/badge/Objective--C-3A95E3?style=for-the-badge&logo=apple&logoColor=white" alt="Objective-C">
  <img src="https://img.shields.io/badge/GitHub_Actions-2671E5?style=for-the-badge&logo=githubactions&logoColor=white" alt="GitHub Actions">
  <img src="https://img.shields.io/badge/License-GPL_v3-blue?style=for-the-badge" alt="GPL-3.0">
</p>

<p align="center">
  <a href="#nouveautés">Nouveautés</a> ·
  <a href="#compiler">Compiler</a> ·
  <a href="docs/tweaks.md">Modifier le code</a>
</p>

<p align="center">
  <img src="docs/screenshots/now-playing.webp" width="16%" alt="Full screen player with lyrics">
  <img src="docs/screenshots/album.webp" width="16%" alt="Album">
  <img src="docs/screenshots/playlist.webp" width="16%" alt="Playlist">
  <img src="docs/screenshots/queue.webp" width="16%" alt="Queue">
  <img src="docs/screenshots/live-activity.webp" width="16%" alt="Live Activity on the lock screen">
  <img src="docs/screenshots/home.webp" width="16%" alt="Home">
</p>

Un tweak Theos, sans jailbreak, qui refait Spotify pour iOS en Liquid Glass. Il s'injecte dans **ta propre** IPA Spotify
déchiffrée, que tu signes avec ton propre certificat. Aucune IPA n'est distribuée ici.

> [!NOTE]
> **Bêta.** Le code compile et ses programmes de test tournent sur un Mac de GitHub à chaque envoi (onglet *Actions*). Les
> nouveautés de cette édition n'ont pas encore été essayées sur un iPhone.

## Ce que fait Vitrine

- **Deux apparences** : l'interface refaite en Liquid Glass, ou celle de Spotify avec des réglages par-dessus.
- **Lecteur** : plusieurs styles, pochettes animées, file d'attente dans le lecteur, vitesse et hauteur du son, réverbération.
- **Paroles** : plusieurs sources, mot à mot, traduction, romanisation, explications, Picture in Picture, écran verrouillé.
- **Son** : égaliseur, corrections de casques AutoEq, son ambiant, balance, karaoké, voix spatiale.
- **Podcasts** : SponsorBlock, silences coupés, retour en arrière après une pause.
- **Et aussi** : DJ sur le téléphone, statistiques d'écoute, vibrations, Live Activity, gestes AirPods, blocage d'artistes,
  télémétrie bloquée, liens partagés nettoyés, 13 langues en plus de l'anglais, dont le français.

## Nouveautés

Ce que cette édition ajoute à Vitrine 1.0.0-beta.30 :

- **Répéter un passage** : « Répéter à partir d'ici », puis « Répéter jusqu'ici », dans le menu ⋯ du lecteur ou dans Vitesse et
  hauteur. Pratique pour apprendre un solo ou des paroles.
- **Moments enregistrés** : un appui sur « Enregistrer ce moment » (menu ⋯ du lecteur), ou un double appui, garde l'endroit exact
  d'une chanson ou d'un podcast. La liste est dans la page Lecteur, et chaque moment se rejoue de là.
- **Versions ignorées** : les versions live, les remix, les versions accélérées ou d'autres mots de ton choix sont passés dès qu'ils
  commencent. « Live Forever » n'est pas une version live, et joue.
- **Ce jour-là** : ce que tu écoutais à la date d'aujourd'hui, les années d'avant, dans les statistiques.
- **Partager en image** : ton temps d'écoute, tes artistes et tes titres d'une période sur une image à partager.
- **Séries d'écoute** : le nombre de jours d'affilée avec de la musique, et ta plus longue série, dans les statistiques.
- **Anciens réglages** : les 12 derniers états de tes réglages sont gardés avant un import, avant une réinitialisation et une fois
  par jour s'ils ont changé. On y revient en un geste.
- **Des corrections** : plusieurs plantages possibles évités, données séparées par compte, minuteries inutiles arrêtées, textes
  non traduits, affichage de droite à gauche. Le détail est dans la
  [liste des changements](CHANGEMENTS.md).

## Ce qui n'y est pas

Trois parties de Vitrine ont été retirées, volontairement : l'état Premium simulé pour un compte gratuit, le blocage des
publicités, et Pixie (clés hors ligne et export des titres). Elles contournent ce que Spotify vend ou protège. Avec un compte
gratuit, les limites de Spotify restent donc celles de Spotify. La liste exacte est dans [NOTICE.md](NOTICE.md).

## Versions

Fait pour Spotify **9.2.10**, compatible avec **9.1.90**. **9.2.0**, **9.2.2**, **9.2.4** et **9.2.6** marchent sans doute.
Le tweak s'accroche aux classes internes de Spotify, qui changent d'une version à l'autre : une autre version peut compiler puis
casser.

| | |
|---|---|
| Interface refaite | **iOS 26 et plus** |
| Interface d'origine | iOS 16.1 et plus |
| Live Activity | iOS 17 et plus |

Avant iOS 26, l'interface refaite ne s'active qu'après un avertissement. Si elle bloque au lancement, Vitrine revient
de lui-même à l'interface de Spotify.

## Compiler

Il te faut une IPA Spotify **déchiffrée** de l'une des versions ci-dessus. Tu obtiens `vitrine-<version>.ipa`, non signée, à
signer avec SideStore, Feather ou un autre outil.

### Avec GitHub Actions, sans Mac

1. Onglet **Actions** › **Build IPA from your own Spotify IPA** › **Run workflow**.
2. Donne le lien direct vers ton `.ipa` déchiffrée. Il est masqué dans le journal.
3. Récupère l'IPA dans les *artifacts* de l'exécution.

> [!IMPORTANT]
> Ce dépôt est public : toute personne connectée à GitHub peut télécharger ce qu'il produit, et une IPA contient l'app de
> Spotify, qu'on n'a pas le droit de redistribuer. Lance plutôt la compilation depuis une copie **privée** du dépôt.

En option : [Clover](docs/clover.md) (effets de shaders derrière le lecteur et les paroles),
[32 icônes d'EeveeSpotify](docs/eevee-icons.md), et [l'ouverture des liens Spotify depuis Safari](docs/safari-links.md), qui
demande un App ID de plus à la signature.

### Sur un Mac

Theos dans `~/theos` et Xcode avec un SDK iPhoneOS 26 ou plus récent, puis :

    brew install make ldid xz zsign libimobiledevice
    uv tool install "cyan @ git+https://github.com/asdfzxcvbn/pyzule-rw"

Mets l'IPA déchiffrée dans `ipa/`, puis :

    make release    # out/vitrine-<version>.ipa, prête à signer
    make install    # la même, signée avec ton certificat et installée en USB ou en Wi-Fi

`make install` lit `SIGN_P12`, `SIGN_PROFILE` et `SIGN_P12_PASSWORD` dans `.signing.env` (copie `.signing.env.example`).
`CLOVER=1`, `SHADERS=pack.zip`, `EEVEE_ICONS=1` et `SAFARI_LINKS=1` ajoutent les options. La première compilation met une minute
à lire les réglages internes de Spotify dans ton IPA.

`scripts/pipeline.sh <ipa> --no-flex --keep-watch` garde l'app Apple Watch de Spotify (**jamais testé**, Series 9, Ultra 2 et
plus récentes seulement).

### Depuis Linux ou Windows (**jamais testé**)

Compile avec GitHub Actions, puis installe l'IPA avec [xtool](https://xtool.sh) : `xtool auth`, puis
`xtool install vitrine-<version>.ipa`. Sous Windows, xtool passe par WSL et
[usbipd-win](https://github.com/dorssel/usbipd-win).

<a name="signing"></a>
### Signature

Signe avec un identifiant de bundle égal à l'App ID de ton certificat. Sinon l'app marche, mais toucher le lecteur sur l'écran
verrouillé ne l'ouvre pas ; au premier lancement, elle te dit quel identifiant utiliser. Dans Feather, copie l'App ID dans
**Identifier** et laisse **PPQ protection** désactivé. AltStore, SideStore et Sideloadly s'en occupent seuls.

Avec un identifiant Apple gratuit, l'app expire au bout de 7 jours : réinstalle-la. L'app garde l'identifiant de Spotify, donc
elle remplace le vrai Spotify.

## Vérifier le code

    make check              # toutes les vérifications des sources et les tests en C, sur n'importe quelle machine
    make check-harnesses    # les programmes de test, sur un Mac avec Theos

## Crédits

- [Vitrine](https://github.com/My-Name-Is-Jeff/vitrine), de My-Name-Is-Jeff, dont vient presque tout ce dépôt, et
  [spoti.pw](https://github.com/skopevoj/spoti.pw), de Vojtěch Škopek, dont vient Vitrine.
- Les sources de paroles et SponsorBlock viennent
  d'[EeveeSpotify Reincarnated](https://github.com/SideloadLabs/EeveeSpotifyReincarnated).
- [Clover](https://github.com/SpyGdev/Clover), de SpyGdev, fait les effets de shaders.
- [Theos](https://theos.dev) compile, [cyan](https://github.com/asdfzxcvbn/pyzule-rw) injecte, et
  [FLEX](https://github.com/FLEXTool/FLEX), dans la version AutoFLEX de hopeless, inspecte.
- Les paroles AMLL viennent d'[AMLL TTML DB](https://github.com/amll-dev/amll-ttml-db) (CC0).

Sous licence [GPL-3.0](LICENSE). Ce projet n'est pas affilié à Spotify.
