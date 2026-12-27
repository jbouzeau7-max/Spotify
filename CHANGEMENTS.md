# Tout ce qui a changé

Ce que cette édition change par rapport à [Vitrine](https://github.com/My-Name-Is-Jeff/vitrine) 1.0.0-beta.30, dont elle part.
Version 1.1.0-beta.1. Le journal court, celui que l'app affiche, est [CHANGELOG.md](CHANGELOG.md).

## Ajouté

- **Répéter un passage.** « Répéter à partir d'ici » marque le début, « Répéter jusqu'ici » marque la fin, et le passage tourne en
  boucle jusqu'à « Arrêter de répéter ». Dans le menu ⋯ du lecteur (interface repensée) et dans Vitesse et hauteur.
- **Moments enregistrés.** Garde l'endroit exact d'une chanson ou d'un podcast et le rejoue de là, 2 secondes avant. Dans le menu ⋯ du
  lecteur (interface repensée), ou avec un double appui ou un appui long à choisir dans les réglages. La liste est dans
  Lecteur › Moments enregistrés : 500 au plus, et elle suit les sauvegardes des réglages.
- **Versions ignorées.** Passe les chansons Live, Remix, Sped Up, Slowed, Nightcore, Karaoke, Instrumental, Acoustic, Commentary, ou
  avec un mot de ton choix. Seul ce qui est entre parenthèses ou après un tiret compte : « Live Forever » joue. Dans
  Lecteur › Artistes et titres bloqués. Rien n'est ignoré tant que la liste est vide.
- **Ce jour-là.** Ce que tu écoutais à la date d'aujourd'hui, les années d'avant. Dans Statistiques d'écoute.
- **Partager en image.** Le temps d'écoute, les 5 premiers artistes et les 5 premiers titres d'une période sur une image. Elle est
  dessinée sur le téléphone et n'en sort que si tu la partages.
- **Plus fort** et **Fort et clair.** Deux préréglages dans Effets audio, pour monter le son au-delà du volume de Spotify : 5 à 6 dB de
  plus, avec un limiteur qui retient les pointes. Le second met aussi les basses et les voix en avant.
- **Jours d'affilée.** Ta série de jours avec de la musique, et ta plus longue. Dans Statistiques d'écoute.
- **Anciens réglages.** Les 12 derniers états de tes réglages, gardés avant un import, avant une remise à zéro et une fois par jour
  s'ils ont changé. On revient à l'un d'eux en un geste.
- **Deux pages de réglages à part**, pour les podcasts et pour la confidentialité.

## Corrigé

- **Pochettes animées.** Une image sans contenu ou sans heure dans la vidéo pouvait fermer Spotify : elle est écartée. Chaque image
  rend sa mémoire tout de suite, et une vidéo ratée ne laisse plus de fichier derrière elle. Le plantage vu une fois sur le Mac de
  GitHub n'est pas revenu en 90 essais, mais sa cause n'est pas prouvée.
- **Accueil.** Un plantage possible quand une ligne quittait la liste pendant le dessin de l'en-tête.
- **Barre d'onglets.** Un plantage possible au lancement si Spotify donne un onglet sans titre.
- **DJ.** Un message ou un titre de la file sans texte ne peut plus le faire planter.
- **Plusieurs comptes.** La session du DJ, les écoutes des autres appareils et les rubriques de l'accueil sont gardées pour chaque compte :
  l'un ne voit plus ce que l'autre a laissé.
- **Batterie.** Deux minuteries tournaient pour rien : celle de l'éditeur SponsorBlock en arrière-plan, et celle des paroles de l'écran
  verrouillé une fois les paroles coupées.
- **Langues.** Textes jamais traduits (raccourcis clavier, bannière SponsorBlock, deux menus) ajoutés dans les 13 langues, et 417 lignes
  qui ne servaient plus retirées.
- **Arabe et hébreu.** La courbe de l'égaliseur, la carte Karaoké et la recherche suivent le sens de lecture de droite à gauche.

## Plus rapide

- **Couleur d'accent.** Vérifiée pour chaque couleur créée par l'app : le calcul est fait une fois au lancement.
- **Police.** Chaque texte demandait sa police en écrivant une phrase entière pour la retrouver : la recherche est directe.
- **Playlists.** Les réglages éteints ne coûtent presque plus rien à chaque ligne dessinée.

Ces gains sont dans le code ; ils n'ont pas été chronométrés sur un iPhone.

## Retiré, volontairement

Le Premium simulé pour un compte gratuit, le blocage des publicités, Pixie (clés hors ligne et export des titres), et « Ajouter à la file »
pour un album entier, qui n'existait qu'avec le Premium simulé. Ces parties contournent ce que Spotify vend ou protège.

## Tests et GitHub

- L'app est compilée et 81 programmes de test tournent sur un Mac à chaque publication.
- Un contrôle du projet d'origine disait toujours « réussi » sous Linux sans rien vérifier. Il vérifie vraiment, et un test le prouve.
- Des tests qui échouaient à cause du Mac de GitHub, et non de l'app, tiennent compte de la machine : 14 échouaient au départ, aucun
  maintenant.
- Les nouvelles pages s'ouvrent dans un simulateur d'iPhone, avec une capture de chacune.
- Le même commit n'est plus testé jusqu'à trois fois.

## Pas encore réglé

- Sur iOS 26, la feuille de partage s'ouvre trop étroite dans le simulateur. Le défaut vient de l'app d'origine ; une première correction
  n'a pas suffi.
- Rien n'a encore été essayé sur un vrai iPhone.
