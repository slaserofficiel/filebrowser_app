# FileBrowser App 📂

Une application Flutter moderne, rapide et sécurisée pour gérer vos fichiers à distance via l'API Filebrowser.

## 🚀 Description
FileBrowser App vous permet de naviguer, visualiser, télécharger et partager vos fichiers stockés sur votre serveur personnel. L'application met l'accent sur la sécurité et la fluidité d'utilisation, en offrant une interface native élégante sur Android et iOS.

## ✨ Fonctionnalités
- **Navigation Intelligente** : Explorez vos dossiers et fichiers avec une interface fluide.
- **Sécurité Biométrique** : Verrouillage de l'application via empreinte digitale ou reconnaissance faciale (local_auth).
- **Gestion de Fichiers** : 
    - Visualisation de documents et images.
    - Téléchargement sécurisé en local.
    - Création de liens de partage avec gestion d'expiration.
    - Upload de fichiers depuis votre mobile.
- **Sécurité Réseau** : Configuration stricte pour forcer le trafic HTTPS.
- **Architecture Propre** : Utilisation du Pattern Repository et gestion d'état avec Riverpod pour une maintenance facilitée.

## 🛠️ Stack Technique
- **Framework** : Flutter (Dart)
- **Gestion d'état** : Riverpod
- **Navigation** : GoRouter
- **Réseau** : Dio (avec intercepteurs pour la gestion de session)
- **Stockage local** : Flutter Secure Storage (pour les JWT)
- **Authentification** : local_auth (Biométrie)

## 📋 Prérequis
- Flutter SDK (version la plus récente recommandée).
- Un serveur tournant avec l'instance [Filebrowser](https://filebrowser.org/).
- Android 6.0+ (API 23) ou iOS 12+ pour le support biométrique.

## ⚙️ Installation
1. Clonez le dépôt :
   ```bash
   git clone https://github.com/slaserofficiel/filebrowser_app.git
   ```
2. Installez les dépendances :
   ```bash
   flutter pub get
   ```
3. Lancez l'application :
   ```bash
   flutter run
   ```

## 🛡️ Sécurité
L'application implémente plusieurs couches de protection :
- Stockage sécurisé des jetons d'authentification.
- Interception automatique des sessions expirées (401).
- Utilisation de `FlutterFragmentActivity` pour une intégration native sécurisée de la biométrie.
