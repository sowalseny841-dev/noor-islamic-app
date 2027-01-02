# Changelog

All notable changes to this project will be documented in this file.

## [2.2.2] - 2027-01-02

### Sécurité et confidentialité
- Position approximative uniquement : Noor ne demande plus la position
  précise (suffisante pour les horaires de prière et la Qibla).
- Notifications : les récepteurs de la bibliothèque de notifications ne sont
  plus accessibles aux autres applications (une appli malveillante pouvait
  afficher une fausse notification au nom de Noor) ; le service d'écoute des
  notifications n'accepte que le système.
- Retrait d'un service « appel téléphonique » et d'une permission inutilisés.
- Release : la version saisie est validée (X.Y.Z), une release sans clé de
  production est refusée, droits du jeton GitHub réduits au minimum et
  actions tierces épinglées sur un commit précis.
- Politique de confidentialité mise à jour (position approximative, adresse
  IP vue par les serveurs du Coran, sauvegarde Android).

## [2.2.1] - 2026-12-19

### Corrigé
- Icône de l'application : le logo Noor (croissant et étoile) s'affiche enfin
  sur l'écran d'accueil et dans le menu des applications, au lieu d'un carré
  vert vide. Icône adaptative Android 8+ et icône à thème Android 13+.

## [2.2.0] - 2026-12-18

### Ajouté
- Application en trois langues : français, anglais et arabe (interface de
  droite à gauche). Langue du téléphone par défaut, modifiable dans les
  Réglages et dès l'écran d'accueil.
- Contenu religieux en anglais : traduction des 78 azkar et de leurs mérites,
  du tasbih, des 99 noms et des versets du jour ; sources des hadiths en
  anglais et en arabe.
- Coran : traduction Sahih International en anglais ; en arabe, le texte
  seul, sans traduction.
- Notifications d'adhan, dates (mois hégiriens, jours) et fêtes dans la
  langue choisie.

### Modifié
- En arabe, les doublons (noms arabes secondaires, translittérations,
  traductions) sont masqués.

## [2.1.0] - 2026-12-17

### Ajouté
- Suivi des prières : cocher les cinq prières accomplies, série de jours
  consécutifs et historique des 14 derniers jours (stocké sur l'appareil)

### Supprimé
- Fil communautaire « Ummah » (contenu fictif) et entrée « Mon profil »
- Tuiles « Bientôt disponible » (Mosquée, Galerie, Dua, Traqueur) et
  boutons sans effet (écran de prière, tasbih)
- 20 dépendances inutilisées ; permissions Android et iOS non utilisées

### Corrigé
- Horaires de prière affichés en UTC au lieu de l'heure locale
- Méthode « France/UOIF » (12°/12°) ; horaires recalculés au changement de jour
- L'écran de sourate affichait toujours Al-Fatiha ; basmala dupliquée et
  affichée sur At-Tawbah ; signets confondus entre sourates
- Liste des sourates qui ne se rafraîchissait pas après chargement
- Qibla : points cardinaux faux, absence de boussole non gérée
- Calendrier qui plantait (formats de date fr non initialisés)
- Azkar : la page ne suivait pas l'avancement automatique
- Tasbih : un tap perdu à chaque fin de tour
- Sources de hadiths erronées, dhikr sans source (Basmala « 21 fois »)

### Ajouté
- 13 méthodes de calcul, Asr hanafite, ajustements, hautes latitudes, format 24 h
- Adhans programmés sur 7 jours en alarme exacte
- Récitation audio du Coran (7 récitateurs), juz, reprise de lecture
- 78 azkar sourcés, 99 noms d'Allah, verset du jour
- Décalage hégirien ±2 jours ; commémorations discutées masquables
- Localisation par GPS ou par saisie de ville
- Tests unitaires et CI bloquante (analyse + tests sous plusieurs fuseaux)

## [2.0.0] - 2026-07-24

### Fixed
- Corrige tous les bugs
- Amélioration générale de la stabilité de l'application

### Changed
- Mise à jour de la version majeure avec corrections complètes

---

## Format

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
