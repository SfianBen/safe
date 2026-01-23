SafeVault 🛡️
Gestionnaire de Mots de Passe Local Sécurisé & Chiffré
Auteur : [Ton Nom] Contexte : Projet École d'Ingénieur - Sécurité Mobile & Architecture Logicielle Stack : Flutter, Riverpod, Hive (AES-256), Clean Architecture

1. Vue d'ensemble
   SafeVault est une application mobile de gestion de secrets (mots de passe, notes) fonctionnant 100% hors-ligne. Elle se distingue par une architecture de sécurité avancée incluant un Double Coffre (Panic Mode) : selon le code PIN entré au démarrage, l'application ouvre soit le coffre réel, soit un coffre leurre, rendant la coercition inefficace.

2. Architecture Logicielle
   Le projet respecte scrupuleusement la Clean Architecture pour garantir la séparations des responsabilités et la testabilité.

lib/
├── core/           # Outils transverses (Thème, Router, Utils Crypto)
├── data/           # Couche Données (Implémentation Hive, Secure Storage)
├── domain/         # Couche Métier (Règles business, Entités)
└── presentation/   # Couche UI (Ecrans, Widgets, Riverpod Providers)
Presentation Layer : Utilise flutter_riverpod pour la gestion d'état réactive. L'UI est passive et réagit aux changements d'état des Providers.

Domain Layer : Contient la logique pure (ex: calcul de robustesse, règles de validation).

Data Layer : Gère la persistance chiffrée. Le VaultRepository fait l'interface entre l'application et la base de données Hive.

3. Sécurité & Chiffrement (Détails Techniques)
   C'est le cœur du projet. Voici comment les données sont protégées.

A. Stockage des Clés (Keychain / Keystore)
Nous n'utilisons jamais de stockage en clair pour les secrets critiques. Nous utilisons flutter_secure_storage qui exploite le Keychain (iOS) et le Keystore (Android) pour stocker :

Les Hashs des PINs (Principal et Panique).

Les Clés de chiffrement AES-256 (une pour chaque coffre).

Le Sel (Salt) cryptographique unique généré à l'installation.

B. Chiffrement de la Base de Données
Les données (titres, mots de passe, notes) ne sont pas stockées dans une base SQL classique.

Technologie : Hive (NoSQL rapide).

Algorithme : AES-256 (Advanced Encryption Standard).

Implémentation : Chaque "Boîte" (Box) Hive est ouverte avec une clé de 256 bits générée aléatoirement (HiveAesCipher). Sans cette clé, le fichier .hive sur le téléphone est illisible.

C. Gestion des PINs & Authentification
Le PIN utilisateur n'est jamais stocké.

À la création (Setup), on génère un Salt aléatoire.

On calcule : Hash = SHA-256(PIN + Salt).

Seul ce Hash est stocké dans le stockage sécurisé.

À la connexion, on re-calcule le hash de l'entrée utilisateur et on compare.

4. Flux de Données (Data Flow)
   Flux d'Authentification (Le "Switch" Logique)
   C'est ici que se joue la fonctionnalité "Double Coffre".

L'utilisateur saisit 4 à 8 chiffres sur le LoginScreen.

Le AuthController récupère le Salt et hache l'entrée.

Branchement conditionnel :

SI InputHash == StoredMainPinHash : Récupération de la Clé AES A -> Ouverture de la Boîte Hive A (Coffre Principal).

SI InputHash == StoredPanicPinHash : Récupération de la Clé AES B -> Ouverture de la Boîte Hive B (Coffre Panique).

L'état global de l'application est mis à jour (authenticated), ce qui déclenche la redirection via GoRouter vers le HomeScreen.

Visuellement, l'interface est identique, mais les données chargées sont totalement différentes.

Flux de Lecture/Écriture (CRUD)
UI : L'utilisateur valide un formulaire (AddEditScreen).

Provider : Le VaultNotifier reçoit l'objet PasswordEntry.

Repository : Le VaultRepository vérifie si une transformation est nécessaire.

Hive : L'objet est sérialisé en binaire, chiffré à la volée avec la clé AES active, et écrit sur le disque.

5. Fonctionnalités Avancées & Implémentation
   🛡️ Auto-Lock (Verrouillage Automatique)
   Implémentation : Utilisation d'un Timer Dart dans le AuthProvider.

Chaque interaction utilisateur (toucher l'écran) reset le timer via un Listener global sur le HomeScreen.

Si le timer atteint la limite (ex: 60s) sans interaction, la méthode logout() est appelée, fermant les boîtes Hive et renvoyant au Login.

💣 Auto-Wipe (Terre Brûlée)
Implémentation : Un compteur d'échecs est maintenu dans les SharedPreferences.

Si échecs > seuil_configuré (ex: 10), la fonction wipeData() est déclenchée.

Elle supprime physiquement les fichiers .hive et efface toutes les clés du SecureStorage, rendant toute récupération impossible.

⏳ Coffre Temporaire (TTL)
Chaque entrée possède un champ optionnel expiryDate.

À chaque ouverture du coffre (initialize dans VaultRepository), une fonction de nettoyage parcourt la liste.

Si DateTime.now().isAfter(entry.expiryDate), l'entrée est silencieusement supprimée avant même d'être affichée à l'utilisateur.

💪 Analyseur de Robustesse
Calcul local en temps réel (pas d'API externe pour la sécurité).

Algorithme basé sur des Regex (Présence Majuscules, Minuscules, Chiffres, Symboles) et la longueur.

Score normalisé de 0.0 à 1.0 pour animer la barre de progression.

6. Guide d'Installation pour Développement
   Pré-requis : Flutter SDK > 3.0

Cloner le projet et installer les dépendances :

Bash
flutter pub get
Génération de code (Obligatoire pour Hive & Riverpod) : Comme nous utilisons des annotations (@HiveType), il faut générer les adaptateurs :

Bash
flutter pub run build_runner build --delete-conflicting-outputs
Configuration des Assets : Vérifier que uses-material-design: true est bien présent dans pubspec.yaml pour les icônes.

Lancement :

Bash
flutter run
7. Limitations & Améliorations Futures
   Biométrie : L'ajout de local_auth permettrait de déverrouiller le coffre principal via FaceID/Fingerprint (le coffre panique nécessitant toujours le code manuel).

Argon2 : Remplacer SHA-256 par Argon2id pour une résistance accrue aux attaques par force brute sur le hash du PIN.

Sync Cloud : Actuellement 100% local. Une synchro chiffrée de bout en bout (E2EE) pourrait être envisagée.