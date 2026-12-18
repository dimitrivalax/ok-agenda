# 03 — Design System & Internationalisation

> **Référence visuelle** : Captures d'écran Honor 600 Smart (`documents/images/`) — esthétique MagicOS épurée, cartes arrondies flottantes, accent orange-corail vif.
> **Références liées** : [01-ARCHITECTURE-TECHNIQUE.md](./01-ARCHITECTURE-TECHNIQUE.md) · [05-SPEC-CALENDRIER.md](./05-SPEC-CALENDRIER.md)

---

## 1. Palette de couleurs (Clair & Sombre)

L'application supporte trois modes configurables dans les Paramètres : **Système** (défaut), **Clair** et **Sombre**.

### 1.1 Tokens de couleurs

| Token sémantique | Mode Clair (Honor MagicOS) | Mode Sombre (adaptatif) | Usage principal |
| :--- | :--- | :--- | :--- |
| `brandPrimary` | `#F2542D` | `#FF6E4A` | Jour actif cerclé, onglet actif, bouton `+` du FAB, liens d'action (« Ajouter un rappel », « Ajouter une image »), ligne heure courante |
| `brandPrimaryContainer` | `#FFEAE4` | `#3D1F17` | Surbrillance légère, état sélectionné secondaire |
| `background` | `#F5F6F8` | `#0F1115` | Fond global des écrans (`Scaffold`) |
| `surface` | `#FFFFFF` | `#1A1D24` | Cartes arrondies, bottom sheets, barre de navigation, FAB |
| `surfaceVariant` | `#ECEDF0` | `#252A34` | Fond des pilules segmentées (`Année\|Mois\|...`), champ de recherche, chips date/heure |
| `surfaceSelectedPill` | `#FFFFFF` | `#323846` | Élément actif dans un contrôle segmenté en pilule |
| `textPrimary` | `#1A1A1A` | `#F3F4F6` | Titres, dates de semaine, libellés principaux |
| `textSecondary` | `#757880` | `#9CA3AF` | Week-ends (SAM./DIM.), sous-titres, heures sur la grille, événements passés grisés |
| `textTertiary` | `#B0B4BC` | `#6B7280` | Jours hors mois courant, placeholders |
| `divider` | `#ECEEF2` | `#2B303B` | Lignes fines dans les cartes et grille horaire |
| `weatherGradientStart` | `#3568C9` | `#244894` | Début du dégradé bleu de la carte Météo (*Ma journée*) |
| `weatherGradientEnd` | `#6994DB` | `#3A61A8` | Fin du dégradé bleu de la carte Météo |
| `success` | `#2EAD6B` | `#3ECF82` | Validation, tâche complétée |
| `warning` | `#F59E0B` | `#FBBF24` | Priorité moyenne, alerte modérée |
| `danger` | `#E53935` | `#EF5350` | Priorité haute, tâche en retard, suppression |

### 1.2 Couleurs d'agendas, catégories et étiquettes (Palette pré-définie)
8 couleurs harmonisées disponibles pour les agendas locaux, listes *À faire* et dossiers/étiquettes *Notes* :
- Corail `#F2542D` · Bleu `#2F7CF6` · Violet `#7E7DF0` · Vert `#2EAD6B` · Ambre `#F59E0B` · Rose `#EC4899` · Cyan `#06B6D4` · Ardoise `#64748B`.

---

## 2. Typographie, Espacements & Arrondis

### 2.1 Typographie
Police sans-serif système moderne (`Roboto` sur Android / `SF Pro` sur iOS via `ThemeData` Material 3, `useMaterial3: true`) :

| Style | Taille | Graisse | Usage |
| :--- | :--- | :--- | :--- |
| `pageTitle` | 22 sp | SemiBold (600) | Titre AppBar (`Déc. 2026`, `Ma journée`, `Tout`, `Notes`, `Paramètres`) |
| `sectionHeader` | 13 sp | Medium (500) | En-têtes de section majuscules (`VENDREDI 3 JUILLET`, `PARAMÈTRES D'AFFICHAGE`) |
| `cardTitle` | 16 sp | Medium (500) | Titre événement, titre tâche, titre note, libellé paramètre |
| `body` | 14 sp | Regular (400) | Descriptions, sous-titres, détails d'horaire |
| `caption` | 12 sp | Regular/Medium | Jours de semaine (`LUN.`, `MAR.`), labels barre inférieure, métadonnées |
| `calendarDay` | 17 sp | Medium (500) | Numéros de jours en vue Mois / Semaine |
| `yearMiniDay` | 11 sp | Regular (400) | Numéros de jours dans les mini-calendriers de la vue Année |

### 2.2 Espacements & Rayons d'arrondi
- **Marge horizontale écran** : `16 dp`.
- **Espacement entre cartes groupées** : `12 dp`.
- **Padding interne des cartes** : `16 dp` horizontal, `14 dp` vertical.
- **Rayons d'arrondi (`BorderRadius`)** :
  - Cartes standards (événements, tâches, groupes de paramètres, carte météo) : `20 dp`.
  - Bottom sheets (ajout événement, ajout rapide tâche, filtres) : `24 dp` (coins supérieurs).
  - Contrôles segmentés, champs recherche, chips date/heure, badges : `999 dp` (forme pilule).
  - Bouton FAB `+` : circulaire `56 × 56 dp`, fond `surface` (`#FFFFFF` clair / `#252A34` sombre), icône `+` `brandPrimary` (`#F2542D`), ombre douce (`elevation: 6`, `shadowColor` noir 12 %).

---

## 3. Composants réutilisables (`lib/core/widgets/`)

### 3.1 Barre de navigation inférieure (`OkBottomNavBar`)
- **4 onglets** fixes en bas de l'écran :
  1. `Événements` (icône calendrier arrondi) — `ValueKey('nav_tab_calendar')`
  2. `Ma journée` (icône calendrier portant le numéro du jour courant, ex. `18`) — `ValueKey('nav_tab_my_day')`
  3. `À faire` (icône coche dans un cercle) — `ValueKey('nav_tab_tasks')`
  4. `Notes` (icône bloc-notes / document) — `ValueKey('nav_tab_notes')`
- **Style** : fond `surface` sans bordure lourde ; icône active pleine `brandPrimary` + texte `brandPrimary` ; icône inactive grisée `textTertiary` + texte `textSecondary`.

### 3.2 Contrôle segmenté en pilule (`OkSegmentedPill<T>`)
- Fidèle aux captures Honor (`Année | Mois | Semaine | Jour | Événements` dans le Calendrier et `Événements | À faire | Notes` dans la Recherche).
- Conteneur pilule `surfaceVariant`, hauteur `42 dp`, padding interne `4 dp`.
- Segment actif dans une pilule `surfaceSelectedPill` avec transition animée (`AnimatedAlign` / `200 ms`, `Curves.easeOutCubic`), texte `textPrimary` SemiBold.

### 3.3 Bouton d'action flottant (`OkFloatingAddButton`)
- Cercle blanc (`surface`) avec icône `+` orange-corail (`brandPrimary`), ombre portée douce.
- Comportement contextuel selon l'onglet actif :
  - `Événements` / `Ma journée` : ouvre le bottom sheet plein écran *Ajouter un événement*.
  - `À faire` : ouvre le bottom sheet d'*ajout rapide de tâche* au-dessus du clavier.
  - `Notes` : ouvre l'éditeur de nouvelle note.

### 3.4 Carte groupée (`OkGroupedCard`)
- Conteneur `surface` arrondi `20 dp` regroupant plusieurs lignes séparées par un fin `Divider` (`divider`, indent `16 dp`), utilisé dans les formulaires d'événement et l'écran *Paramètres*.

### 3.5 Indicateur d'heure courante (`CurrentTimeLine`)
- **Vue Jour** : pilule `brandPrimary` à gauche affichant l'heure exacte (`08:26`, texte blanc `11 sp` SemiBold) prolongée par une ligne horizontale `brandPrimary` de `1.5 dp` sur toute la largeur.
- **Vue Semaine** : point plein `brandPrimary` (`6 dp`) au bord gauche de la colonne du jour courant prolongé par une ligne `1.5 dp` sur la largeur de la colonne.

### 3.6 Menu filtre flottant (`OkFilterMenu`)
- Carte flottante blanche arrondie `20 dp` avec ombre douce, ancrée sous l'icône entonnoir (`Filter`), affichant des groupes d'options séparés par une fine bordure avec coche `✓` à droite pour les options actives (cf. capture `082741`).

### 3.7 Poignée de bottom sheet (`OkSheetHandle`)
- Chevron discret ou barre pilule centrée (`36 × 4 dp`, `textTertiary`) en haut des bottom sheets et du tiroir mensuel.

---

## 4. Internationalisation (`l10n`)

- Configuration via `l10n.yaml` + `flutter_localizations` + `intl`.
- Fichiers ARB :
  - `lib/l10n/app_fr.arb` (**locale par défaut et de référence**)
  - `lib/l10n/app_en.arb` (**traduction complète anglaise**)
- **Règles strictes** :
  - Aucune chaîne lisible par l'utilisateur codée en dur dans `lib/features/` (tout passe par `context.l10n.<key>`).
  - Formatage des dates, mois abrégés (`Déc. 2026` / `Dec 2026`), noms de jours (`LUN.`, `MAR.` / `MON`, `TUE`), formats horaires (`24h` en FR, adaptatif locale/système) gérés exclusivement via `intl` (`DateFormat`).
  - Pluralisation ARB obligatoire pour les compteurs (`Aucune date (4)`, `10 minutes avant`, `3 tâches`, etc.).

---

## 5. Identité visuelle : Logo (App Icon) & Splash Screen (iOS & Android)

### 5.1 Direction créative validée du Logo Ok-Agenda (Variante 2B)
- **Style** : minimaliste, lumineux, cohérent avec les cartes blanches arrondies MagicOS / Honor.
- **Composition validée (2B)** :
  - **Fond clair** : `#F5F6F8` (`background` clair) pour l'icône complète iOS / Android Adaptive Background.
  - **Feuille de note en arrière-plan** : carte arrondie corail très pâle (`#FCE0D8` clair / `#3D241E` sombre) légèrement inclinée en haut à droite, évoquant le module **Notes**.
  - **Carte calendrier au premier plan** : carte arrondie blanche (`#FFFFFF` clair / `#1E222B` sombre) avec ombre portée douce et bandeau supérieur **orange-corail `#F2542D`** (`#FF6E4A` en sombre), évoquant le **Calendrier**.
  - **Pastille centrale « Ok! »** : cercle plein **orange-corail `#F2542D`** (`#FF6E4A` en sombre) — clin d'œil direct au jour actif cerclé de la vue Mois Honor — contenant le texte géométrique arrondi blanc pur **« Ok! »** (évoquant le nom de l'app et la validation des tâches *À faire*).

### 5.2 Assets sources (`assets/branding/`)

| Fichier | Dimensions & format | Usage |
| :--- | :--- | :--- |
| `app_icon.png` | `1024 × 1024 px` PNG RGB opaque (sans canal alpha) | Icône iOS (App Store & SpringBoard) + fallback Android < 8 |
| `app_icon_foreground.png` | `1024 × 1024 px` PNG RGBA transparent (symbole centré dans la safe zone centrale `66 %`, soit ≤ `676 × 676 px`) | Android Adaptive Icon (`ic_launcher_foreground`) sur fond `#F5F6F8` |
| `app_icon_monochrome.png` | `1024 × 1024 px` PNG RGBA monochrome blanc pur sur transparent (safe zone `66 %`) | Android 13+ *Themed Icons* (Material You) |
| `splash_logo_light.png` | `1152 × 1152 px` PNG RGBA transparent (symbole centré dans le cercle de sécurité `768 px` exigé par Android 12+) | Logo centré du Splash Screen en mode clair |
| `splash_logo_dark.png` | `1152 × 1152 px` PNG RGBA transparent (variante carte sombre `#1E222B` + accent `#FF6E4A`, safe zone `768 px`) | Logo centré du Splash Screen en mode sombre |

### 5.3 Spécification du Splash Screen natif (iOS & Android)
- **Mode Clair** :
  - Fond uni `#F5F6F8` (`background` clair) — zéro saut de couleur à la transition vers l'écran principal.
  - Logo centré `splash_logo_light.png`.
- **Mode Sombre** :
  - Fond uni `#0F1115` (`background` sombre).
  - Logo centré `splash_logo_dark.png`.
- **Android 12+ (`SplashScreen` API)** :
  - Configuration dédiée `android_12` avec `color: "#F5F6F8"`, `color_dark: "#0F1115"`, `image: assets/branding/splash_logo_light.png`, `image_dark: assets/branding/splash_logo_dark.png`.
- **iOS (`LaunchScreen.storyboard` + `Images.xcassets`)** :
  - Image centrée générée en `@1x`, `@2x`, `@3x` avec variantes d'apparence *Any* (clair) et *Dark* (sombre).
- **Cycle de vie au démarrage (`lib/main.dart`)** :
  1. Appeler `final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();` puis `FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);`.
  2. Charger les initialisations critiques (base Drift, `app_settings` pour connaître le thème et la locale, `timezone`).
  3. Appeler `FlutterNativeSplash.remove();` dès que l'état initial est prêt (objectif < 400 ms, aucun écran intermédiaire redondant ni flash blanc).

### 5.4 Génération automatisée (`pubspec.yaml`)
Les assets natifs Android (`mipmap-*`, `drawable-*`, `values-night`) et iOS (`AppIcon.appiconset`, `LaunchImage.imageset`, `LaunchScreen.storyboard`) sont générés de façon reproductible via deux packages MIT (compatibles EUPL-1.2) :
- **Icônes** : `icons_launcher` (`dart run icons_launcher:create`) configuré pour iOS (sans alpha), Android Adaptive Icon (`adaptive_background_color: "#F5F6F8"`, `adaptive_foreground_image: "assets/branding/app_icon_foreground.png"`, `adaptive_monochrome_image: "assets/branding/app_icon_monochrome.png"`).
- **Splash Screen** : `flutter_native_splash` (`dart run flutter_native_splash:create`) configuré pour Android (<12 et 12+), iOS, mode clair et mode sombre.
