# 🚀 DbUrlSwitcher

**DbUrlSwitcher** est un script PowerShell permettant de remplacer efficacement des URLs dans des fichiers volumineux (ex : dumps SQL, exports de bases de données ou gros fichiers texte).

Il est conçu pour fonctionner en streaming, sans charger tout le fichier en mémoire.

---

## ✨ Fonctionnalités

- Remplacement rapide d’URLs dans des fichiers lourds
- Gestion du découpage d’URL entre plusieurs blocs de lecture
- Faible consommation de mémoire
- Création d’un fichier de sortie sécurisé
- Protection contre l’écrasement accidentel
- Personnalisation du buffer de lecture

---

## 📦 Cas d’utilisation

Ce script est idéal pour :

- La migration d’un site web vers un nouveau domaine
- Le remplacement d’URL dans une base de données exportée
- La mise en local d’un dump de production
- La transformation de liens dans de très grands fichiers

---

## ⚙️ Prérequis

- Windows PowerShell 5.1+ ou PowerShell 7+
- Un fichier source (ex : .sql, .txt, .dump…)

---

## 🛠️ Paramètres

| Paramètre | Description |
|----------|-------------|
| `-InputPath` | Chemin du fichier source (obligatoire) |
| `-OutputPath` | Chemin du fichier généré |
| `-SourceUrl` | URL actuelle à remplacer |
| `-TargetUrl` | Nouvelle URL |
| `-BufferSizeKB` | Taille du buffer en Ko (entre 128 et 8192) |
| `-Force` | Force l’écrasement du fichier de sortie |

---

## ✅ Exemple d’utilisation

```powershell
.\DbUrlSwitcher.ps1 `
  -InputPath "C:\backup\database.sql" `
  -SourceUrl "https://production.com" `
  -TargetUrl "http://localhost"
```

---

## 🔥 Exemple avec écrasement forcé

```powershell
.\DbUrlSwitcher.ps1 `
  -InputPath "C:\backup\database.sql" `
  -SourceUrl "https://prod.example.com" `
  -TargetUrl "https://test.example.com" `
  -Force
```

---

## 📂 Fichier de sortie

Si aucun `-OutputPath` n’est fourni, le script génère automatiquement :

```
database_local.sql
```

Dans le même dossier que le fichier source.

---

## 🧠 Fonctionnement interne

- Lecture par blocs (chunks)
- Protection contre la coupure d’URL entre deux buffers
- Remplacement sécurisé via `.Replace()`
- Encodage UTF-8 conservé

---

## 🏁 Résultat

À la fin, le script affiche :

```
Terminé. Fichier généré : chemin\du\fichier.sql
```

---

## 👨‍💻 Auteur

Projet créé pour faciliter la migration et la reconfiguration d’URLs dans des bases de données volumineuses.
