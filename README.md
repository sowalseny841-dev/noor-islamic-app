# Noor نور — Application Islamique Complète

Une application mobile islamique premium développée avec **Flutter 3.29**, **GetX** et **Clean Architecture**.

## Fonctionnalités

| Feature | Description |
|---|---|
| 🕌 **Prières & Azan** | 13 méthodes de calcul, Asr majorité/hanafite, ajustements, hautes latitudes, adhans programmés 7 jours |
| 📖 **Saint Coran** | 114 sourates (uthmani + Hamidullah), récitation audio (7 récitateurs), signets, juz, reprise, cache hors-ligne |
| 🌿 **Azkar** | 78 invocations sourcées (Hisn al-Muslim) en 9 catégories, progression quotidienne |
| 📿 **Tasbih** | 12 dhikr avec mérites et références, tours et total |
| ✨ **99 noms d'Allah** | Liste complète avec recherche |
| 📅 **Calendrier** | Convertisseur grégorien ↔ hégirien, décalage ±2 jours, prochaines fêtes |
| 🧭 **Qibla** | Boussole orientée nord réel, aiguille de la Qibla, guidage gauche/droite |
| ⚙️ **Réglages** | Localisation GPS ou ville, méthode, madhab, ajustements, thème, langue |
| 🌐 **Langues** | Français, anglais et arabe (interface RTL) ; traductions du Coran et des azkar selon la langue |

## Structure du Projet

```
lib/
├── core/
│   ├── constants/         # AppConstants
│   ├── i18n/              # AppLang, AppTranslations (en, ar ; la clé est le texte français)
│   ├── theme/             # AppColors, AppTheme, AppTextStyles
│   ├── utils/             # PrayerTimeUtils, HijriUtils
│   └── widgets/           # GradientBackground, NoorAppBar
├── features/
│   ├── splash/            # SplashScreen
│   ├── onboarding/        # OnboardingScreen (4 pages)
│   ├── home/              # HomeScreen + MainNavigationScreen
│   ├── prayer/            # PrayerScreen + AzanScreen + PrayerController
│   ├── azkar/             # AzkarListScreen + AzkarDetailScreen + Controller
│   ├── quran/             # QuranScreen + QuranSurahScreen + Controller
│   ├── tasbih/            # TasbihScreen + Controller
│   ├── calendar/          # CalendarScreen (Hijri + Gregorian)
│   └── settings/          # SettingsScreen + QiblaScreen
└── shared/
    ├── models/            # PrayerModel, AzkarModel
    └── services/          # StorageService, LocationService, NotificationService
assets/
├── json/
│   ├── azkar.json         # 78 azkar sourcés, 9 catégories
│   ├── tasbih.json        # 12 dhikr avec références
│   └── names_of_allah.json # 99 noms d'Allah
└── fonts/                 # Amiri, ScheherazadeNew, NotoNaskhArabic
```

## Installation

### Prérequis
- Flutter 3.29 (version de la CI)
- Dart 3.0+
- Android SDK 21+ / iOS 12+

### Étapes

```bash
# 1. Cloner le repo
git clone <repo-url>
cd noor_app

# 2. Installer les dépendances
flutter pub get

# 3. Lancer les tests
flutter test

# 4. Lancer l'application
flutter run
```

Les polices arabes (Amiri, Scheherazade New, Noto Naskh Arabic) sont déjà incluses dans `assets/fonts/`.

## Dépendances Principales

```yaml
get: 4.6.6                     # State management
adhan_dart: ^1.2.0             # Calcul des horaires de prière (renvoie de l'UTC → .toLocal())
awesome_notifications: ^0.11.0 # Notifications d'adhan
geolocator / geocoding         # Position et recherche de ville
flutter_compass: ^0.8.0        # Boussole Qibla
just_audio: ^0.9.39            # Récitation du Coran
dio: ^5.4.1                    # API AlQuran.cloud
shared_preferences: ^2.2.3     # Stockage local
# Calendrier hégirien : implémenté dans lib/core/utils/hijri_utils.dart
```

## Permissions Requises

### Android (`AndroidManifest.xml`)
- `ACCESS_COARSE_LOCATION` — Position approximative pour les horaires de prière et la Qibla
- `POST_NOTIFICATIONS` — Notifications Azan
- `SCHEDULE_EXACT_ALARM` — Notifications précises
- `VIBRATE` — Retour haptique Tasbih
- `WAKE_LOCK` — Réveil de l'appareil pour l'adhan
- `RECEIVE_BOOT_COMPLETED` — Reprogrammation des adhans après redémarrage

### iOS (`Info.plist`)
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Pour calculer vos horaires de prière précis</string>
<key>NSMotionUsageDescription</key>
<string>Pour la boussole de la Qibla</string>
```

## Palette de Couleurs

| Couleur | Hex | Usage |
|---|---|---|
| Primary | `#006B3C` | Couleur principale |
| Primary Light | `#00A36C` | Accents, boutons actifs |
| Primary Dark | `#004D2A` | Header, fond sombre |
| Gold | `#D4AF37` | Accents dorés, titres arabes |
| Background Light | `#F5F5F0` | Fond mode clair |
| Background Dark | `#0D1F14` | Fond mode sombre |

## Architecture

L'application suit le pattern **Feature-First Clean Architecture** :

```
feature/
├── data/
│   ├── models/        # Data models
│   └── repositories/  # Repository implementations
├── domain/
│   ├── entities/      # Business entities
│   └── usecases/      # Use cases
└── presentation/
    ├── controllers/   # GetX controllers
    ├── screens/       # UI screens
    └── widgets/       # Feature-specific widgets
```

## Contribuer

1. Fork le projet
2. Créer une branche feature (`git checkout -b feature/nouvelle-fonctionnalite`)
3. Commit vos changements (`git commit -m 'Add: nouvelle fonctionnalité'`)
4. Push sur la branche (`git push origin feature/nouvelle-fonctionnalite`)
5. Ouvrir une Pull Request

---

Développé avec ❤️ pour la communauté musulmane francophone.

**بارك الله فيكم**
