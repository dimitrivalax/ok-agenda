# Tester Ok-Agenda sur un appareil Android

Guide pratique pour installer, exécuter et déboguer **Ok-Agenda** sur un téléphone Android physique (ex. Google Pixel 9) depuis macOS.

---

## 1. Préparer le téléphone Android

1. Ouvrir **Paramètres → À propos du téléphone**.
2. Appuyer **7 fois** sur **Numéro de build** (saisir le code PIN si demandé) pour activer les *Options pour les développeurs*.
3. Ouvrir **Paramètres → Système → Options pour les développeurs**.
4. Activer **Débogage USB** *(et/ou **Débogage sans fil** pour un déploiement en Wi-Fi)*.

---

## 2. Connecter l'appareil au Mac

### Option A — En USB (recommandé)
1. Brancher le téléphone au Mac avec un **câble USB-C de données** (pas un câble de charge uniquement).
2. Sur le téléphone, accepter la fenêtre **« Autoriser le débogage USB ? »** (cocher *Toujours autoriser depuis cet ordinateur*).

### Option B — En Wi-Fi (Débogage sans fil)
Le Mac et le téléphone doivent être sur le même réseau Wi-Fi.

1. Sur le téléphone : **Options pour les développeurs → Débogage sans fil → Associer l'appareil à l'aide d'un code d'association**.
2. Sur le Mac :
   ```bash
   # 1. Associer (IP et port affichés dans la fenêtre d'association)
   adb pair <IP>:<PORT_ASSOCIATION>
   # Saisir le code à 6 chiffres affiché sur le téléphone

   # 2. Connecter (IP et port affichés sur l'écran principal "Débogage sans fil")
   adb connect <IP>:<PORT_PRINCIPAL>
   ```

---

## 3. Vérifier la détection

Depuis la racine du projet :

```bash
flutter devices
```

Le téléphone doit apparaître avec son identifiant (`<DEVICE_ID>`), par exemple :

```text
Pixel 9 (mobile) • 46180DLAQ00604 • android-arm64 • Android 17 (API 37)
```

---

## 4. Lancer l'application

### Mode Debug (développement avec Hot Reload)
Idéal pour développer et inspecter l'application en direct :

```bash
flutter run -d <DEVICE_ID>
```

- `r` dans le terminal : **Hot Reload**
- `R` dans le terminal : **Hot Restart**
- `q` : quitter

### Mode Release (performances réelles, utilisable débranché)

> [!WARNING]
> **Bug connu Flutter (`3.50.1`)** : `flutter run --release` échoue à la compilation Android avec l'erreur :
> `error: package dev.flutter.plugins.integration_test does not exist` dans `GeneratedPluginRegistrant.java`.
> Cela vient du fait que `flutter run --release` inclut la dépendance de dev `integration_test` dans `GeneratedPluginRegistrant.java`, alors que Gradle l'exclut du build release.

Pour contourner ce bug, utilisez **`flutter build apk --release`** (qui filtre correctement les `dev_dependencies`) puis installez l'APK :

```bash
# Compiler l'APK release puis l'installer
flutter build apk --release && flutter install -d <DEVICE_ID>
```

Ou avec `adb` (installation + lancement automatique de l'app) :

```bash
flutter build apk --release \
  && adb -s <DEVICE_ID> install -r build/app/outputs/flutter-apk/app-release.apk \
  && adb -s <DEVICE_ID> shell monkey -p com.ok.agenda -c android.intent.category.LAUNCHER 1
```

> [!NOTE]
> Si le fichier `android/key.properties` n'existe pas localement, `android/app/build.gradle.kts` signe automatiquement le build `release` avec la clé de debug afin de permettre l'installation locale sans configuration supplémentaire.

### Générer un APK plus léger (par architecture)
L'APK universel (`app-release.apk`, ~80 Mo) embarque toutes les architectures ARM. Pour un APK spécifique `arm64-v8a` (Pixel 9 et smartphones Android modernes) :

```bash
flutter build apk --release --split-per-abi
```

L'APK ciblé est généré dans `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`.

---

## 5. Dépannage rapide

| Symptôme | Solution |
| --- | --- |
| Appareil non détecté par `flutter devices` | Vérifier le câble USB, accepter l'autorisation sur l'écran du téléphone, puis relancer `adb kill-server && adb start-server && adb devices`. |
| Erreur `package dev.flutter.plugins.integration_test does not exist` | Utiliser `flutter build apk --release && flutter install -d <DEVICE_ID>` au lieu de `flutter run --release`. |
| Erreurs sur les fichiers générés (`*.g.dart` / `*.freezed.dart`) | Exécuter `flutter pub get && dart run build_runner build --delete-conflicting-outputs`. |
| Conflit de signature à l'installation (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`) | Désinstaller l'ancienne version sur le téléphone : `adb -s <DEVICE_ID> uninstall com.ok.agenda`, puis réinstaller. |
| Consulter les logs Flutter d'une app déjà lancée | `adb -s <DEVICE_ID> logcat \| grep -iE "flutter\|ok\.agenda"` |
