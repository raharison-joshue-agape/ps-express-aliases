<div align="center">

# 🚀 Express Project Aliases

### Des raccourcis CLI pour scaffold des projets **Express** + **TypeScript** complets en quelques secondes

Un ensemble de fonctions pour **Bash (Linux)**, **Zsh (macOS)** et **PowerShell (Windows)** qui génèrent une base de code Express moderne, structurée et prête à l'emploi — sans perdre de temps à tout recréer à chaque projet.

---

[![GitHub stars](https://img.shields.io/github/stars/raharison-joshue-agape/ps-express-aliases?style=for-the-badge&logo=github&logoColor=white&color=gold)](https://github.com/raharison-joshue-agape/ps-express-aliases/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/raharison-joshue-agape/ps-express-aliases?style=for-the-badge&logo=github&logoColor=white&color=blue)](https://github.com/raharison-joshue-agape/ps-express-aliases/forks)
[![GitHub issues](https://img.shields.io/github/issues/raharison-joshue-agape/ps-express-aliases?style=for-the-badge&logo=github&logoColor=white&color=red)](https://github.com/raharison-joshue-agape/ps-express-aliases/issues)
[![License](https://img.shields.io/github/license/raharison-joshue-agape/ps-express-aliases?style=for-the-badge&color=green)](https://github.com/raharison-joshue-agape/ps-express-aliases/blob/main/LICENSE)
[![Repo size](https://img.shields.io/github/repo-size/raharison-joshue-agape/ps-express-aliases?style=for-the-badge&logo=github&logoColor=white)]()

[![Node.js](https://img.shields.io/badge/Node.js-18%2B-339933?style=for-the-badge&logo=nodedotjs&logoColor=white)](https://nodejs.org/)
[![Express](https://img.shields.io/badge/Express-TypeScript-000000?style=for-the-badge&logo=express&logoColor=white)](https://expressjs.com/)
[![Bash](https://img.shields.io/badge/Bash-4.0%2B-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)](https://www.gnu.org/software/bash/)
[![Zsh](https://img.shields.io/badge/Zsh-5.2%2B-F15A24?style=for-the-badge&logo=zsh&logoColor=white)](https://www.zsh.org/)
[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?style=for-the-badge&logo=powershell&logoColor=white)](https://learn.microsoft.com/powershell/)
[![Linux](https://img.shields.io/badge/Linux-ready-FCC624?style=for-the-badge&logo=linux&logoColor=black)](https://www.linux.org/)
[![macOS](https://img.shields.io/badge/macOS-ready-000000?style=for-the-badge&logo=apple&logoColor=white)](https://www.apple.com/macos/)
[![Windows](https://img.shields.io/badge/Windows-ready-0078D6?style=for-the-badge&logo=windows&logoColor=white)](https://www.microsoft.com/windows)

</div>

---

## 📑 Table des matières

- [✨ Fonctionnalités](#-fonctionnalités)
- [⚡ Démarrage rapide](#-démarrage-rapide)
- [🧰 Prérequis](#-prérequis)
- [🐧 Installation Linux](#-installation-linux)
- [🍎 Installation macOS](#-installation-macos)
- [🪟 Installation Windows](#-installation-windows)
- [🔧 Référence des commandes](#-référence-des-commandes)
- [🧩 Architecture et modules](#-architecture-et-modules)
- [📂 Structure du projet](#-structure-du-projet)
- [📖 Aide intégrée](#-aide-intégrée)
- [🧹 Désinstallation](#-désinstallation)
- [🛟 Dépannage](#-dépannage)
- [🤝 Contribution](#-contribution)
- [📄 Licence](#-licence)

---

## ✨ Fonctionnalités

| | |
|---|---|
| ⚡ **Scaffolding en une commande** | Génère un projet Express TypeScript structuré (routes versionnées, contrôleurs, repositories, configs, tests, `.env`, Swagger) depuis une seule commande |
| ⚙️ **100 % TypeScript / ESM** | `strict` + `NodeNext` + `ESNext`, exécution via `tsx`, tests avec `jest` (ts-jest) |
| 🗄️ **Multi-base de données** | MySQL, MariaDB ou PostgreSQL (Sequelize) au choix, avec migrations, seeders et scripts npm `db:*` ; ou **MongoDB** (Mongoose) avec repositories et scripts `db:connect` |
| 📧 **Service email** | `EmailService` avec templates EJS, configuration SMTP complète et **route de test dédiée** |
| 📁 **Uploads de fichiers** | Service Multer (images, documents) avec validation taille/extension, nommage unique et stockage `private/` |
| 📄 **Génération PDF** | `PdfService` (Puppeteer) + templates EJS avec variables dynamiques (factures, rapports), téléchargement ou sauvegarde en `private/pdf` |
| 🔐 **Authentification JWT** | `PasswordService` (bcrypt) + `JwtService` + `authMiddleware` prêts à brancher sur vos routes |
| 🧩 **Architecture modulaire** | Modules thématiques (projet, base de données, auth, email, uploads) chargés depuis un point d'entrée unique |
| 🧠 **Multi-plateforme** | Mêmes commandes, mêmes options, mêmes templates : `new_express` ⇄ `New-Express` |
| 🍎 **macOS / Zsh** | Scripts `.zsh` adaptés au shell par défaut de macOS (syntaxe de prompts zsh) |
| ✅ **Feedback clair** | Messages de progression et de succès à chaque étape de l'installation |

---

## ⚡ Démarrage rapide

> ⏱️ Installation en moins d'une minute : copier le dossier, ajouter une ligne, recharger.

```bash
# Linux — ajouter à ~/.bashrc
. ~/.config/alias/express-project-cli/linux/index.sh
```

```zsh
# macOS — ajouter à ~/.zshrc
. ~/.config/alias/express-project-cli/macos/index.zsh
```

```powershell
# Windows — ajouter au $PROFILE
. "$HOME\.config\alias\express-project-cli\windows\index.ps1"
```

```bash
# Puis, créer son premier projet :
new_express myapp
cd myapp && npm run dev   # → http://127.0.0.1:3000 · docs : http://127.0.0.1:3000/api-docs
```

---

## 🧰 Prérequis

| Exigence | Détail |
|---|---|
| **Node.js** | 18+ avec `npm` disponibles dans le `PATH` |
| **Git** | Installé et accessible (pour l'initialisation optionnelle du projet) |
| **Linux** | bash 4.0+ (ou zsh) |
| **macOS** | Zsh 5.2+ (shell par défaut depuis macOS Catalina) |
| **Windows** | Windows 10/11, Windows PowerShell 5.1+ ou PowerShell 7 |
| **Base de données** *(optionnel)* | MySQL/MariaDB, PostgreSQL ou MongoDB |

---

## 🐧 Installation Linux

### 1. Copier les fichiers dans votre répertoire de configuration

```bash
mkdir -p ~/.config/alias
cp -r linux ~/.config/alias/express-project-cli/
```

### 2. Ouvrir votre fichier de configuration shell

```bash
nano ~/.bashrc        # Bash
nano ~/.zshrc         # Zsh
```

### 3. Importer les aliases

Ajoutez cette ligne à la fin du fichier :

```bash
. ~/.config/alias/express-project-cli/linux/index.sh
```

### 4. Recharger votre configuration

```bash
source ~/.bashrc      # ou : source ~/.zshrc
```

### 5. Créer votre premier projet

```bash
new_express myapp
cd myapp && npm run dev
```

---

## 🍎 Installation macOS

### 1. Copier les fichiers dans votre répertoire de configuration

```bash
mkdir -p ~/.config/alias
cp -r macos ~/.config/alias/express-project-cli/
```

### 2. Ouvrir votre fichier de configuration shell

```bash
nano ~/.zshrc         # Zsh (shell par défaut de macOS)
```

### 3. Importer les aliases

Ajoutez cette ligne à la fin du fichier :

```zsh
. ~/.config/alias/express-project-cli/macos/index.zsh
```

### 4. Recharger votre configuration

```bash
source ~/.zshrc
```

### 5. Créer votre premier projet

```bash
new_express myapp
cd myapp && npm run dev
```

> 💡 Les scripts sont écrits en **Zsh** (le shell par défaut de macOS depuis Catalina) : pas besoin de bash 4+, tout est inclus dans le système.

---

## 🪟 Installation Windows

### 1. Copier les fichiers dans votre répertoire de configuration

```powershell
New-Item -ItemType Directory -Path "$HOME\.config\alias" -Force
Copy-Item -Path "windows" -Destination "$HOME\.config\alias\express-project-cli\" -Recurse
```

### 2. Vérifier que votre profil PowerShell existe

```powershell
Test-Path $PROFILE
```

- `True` → votre profil existe, passez à l'étape 4.
- `False` → créez-le :

```powershell
New-Item -Path $PROFILE -ItemType File -Force
```

### 3. Ouvrir votre profil

```powershell
notepad $PROFILE      # ou : code $PROFILE
```

### 4. Importer les aliases

Ajoutez cette ligne à votre profil :

```powershell
. "$HOME\.config\alias\express-project-cli\windows\index.ps1"
```

### 5. Recharger votre profil

```powershell
. $PROFILE
```

### 6. Créer votre premier projet

```powershell
New-Express myapp
cd myapp
npm run dev
```

---

## 🔧 Référence des commandes

Les fonctions se comportent comme des commandes natives et acceptent les mêmes arguments sur les trois plateformes.

### 🚀 Créer un projet

```bash
# Linux / macOS
new_express myapp
new_express_project myapp
create_express myapp
create_express_project myapp
```

```powershell
# Windows (PowerShell)
New-Express myapp
New-Express-Project myapp
Create-Express myapp
Create-Express-Project myapp
```

Initialise le projet Node (`npm init`), installe les dépendances, et génère l'arborescence TypeScript complète :

```
myapp/
├── app.ts                    # App Express : CORS + sessions + Swagger (/api-docs)
├── main.ts                   # Démarrage du serveur (app.listen)
├── tsconfig.json              # TypeScript strict, NodeNext, ESM
├── jest.config.cjs            # Tests Jest (ts-jest, ESM)
├── app/
│   ├── routes/index.ts        # Routeur principal
│   ├── routes/v1/user.ts      # Endpoints /users
│   ├── routes/groups/         # email.ts, multer.ts (modules optionnels)
│   ├── controllers/           # user.controller.ts
│   ├── repositories/          # BaseRepository + UserRepository
│   └── services/              # response.service.ts + modules optionnels
├── configs/
│   ├── env.ts                 # Settings (.env)
│   ├── database.ts            # Connexion DB (Sequelize : dev/test/prod · Mongoose)
│   ├── sequelize-cli.cjs      # Configuration Sequelize CLI (SQL uniquement)
│   └── connect.ts             # (MongoDB uniquement)
├── database/
│   ├── models/                # index.ts + user.ts
│   ├── migrations/            # 1-create-user.ts (SQL uniquement)
│   └── seeders/               # user.ts (SQL uniquement)
├── docs/main.yaml             # Documentation OpenAPI (servie sur /api-docs)
├── tests/user.test.ts         # Tests async (supertest)
├── .env / .env.example
└── .prettierrc / .prettierignore
```

Au moment du scaffold, une **sélection interactive de la base de données** est proposée :

| Choix | Base de données | ORM / Driver |
|---|---|---|
| `1` | MySQL / MariaDB | Sequelize + `mysql2` |
| `2` | PostgreSQL (défaut) | Sequelize + `pg` + `pg-hstore` |
| `3` | MongoDB | Mongoose |

- **SQL** : Sequelize est initialisé avec migrations, seeders et les scripts npm `db:create`, `db:migrate`, `db:seed`, etc.
- **MongoDB** : Mongoose est initialisé avec modèles, `BaseRepository`, les variables `MONGO_URI` / `MONGO_DB_NAME` et le script npm `db:connect`.

> 💡 Le nom du projet est optionnel : laissez vide pour le saisir interactivement.

### 🗄️ Configurer la base de données

```bash
# Linux / macOS
express_database
```

> 💡 **Windows** : la base de données se configure lors du scaffold via la sélection interactive de `New-Express` (MySQL / MariaDB, PostgreSQL ou MongoDB).

| Choix | Base de données | Driver |
|---|---|---|
| `1` | MySQL | `mysql2` |
| `2` | MariaDB | `mariadb` |
| `3` | PostgreSQL (défaut) | `pg` + `pg-hstore` |
| `4` | MongoDB | `mongoose` |

**SQL** : génère `configs/sequelize-cli.cjs` (environnements dev/test/prod), les répertoires `database/models`, `database/migrations`, `database/seeders`, les variables `DB_*` dans `.env` / `.env.example`, et les scripts npm `db:create`, `db:drop`, `db:migrate`, `db:migrate:fresh`, `db:migrate:fresh:all`, `db:seed`, `db:seed:fresh`, `db:seed:fresh:all`.

```bash
npm run db:create
npm run db:migrate
```

**MongoDB** : génère `configs/database.ts` (connexion Mongoose), `database/connect.ts`, les variables `MONGO_URI` / `MONGO_DB_NAME` dans `.env` / `.env.example`, et le script npm `db:connect`.

```bash
npm run db:connect
```

### 🔐 Configurer l'authentification

```bash
# Linux / macOS
express_auth
# Windows
Express-Auth
```

Installe `bcrypt` et `jsonwebtoken`, et génère :

- `app/services/auth.service.ts` — `PasswordService` (hash/compare bcrypt, 10 rounds) et `JwtService` (`accessToken` 15 min, `refreshToken` 1 jour ou 7 jours si « remember me »)
- `app/middlewares/auth.middleware.ts` — `authMiddleware` (en-tête `Bearer`, codes d'erreur structurés `AUTH_HEADER_MISSING`, `TOKEN_EXPIRED`, `INVALID_TOKEN`, ...)

La variable `CLIENT_SECRET` est ajoutée à `.env` et `.env.example`. Protégez vos routes avec `authMiddleware`.

### 📧 Configurer le service email

```bash
# Linux / macOS
express_mailer
# Windows
Express-Mailer
```

Installe `nodemailer` et `ejs`, crée `app/templates/`, et génère un `EmailService` asynchrone (transporter SMTP + rendu de template) avec la configuration `SMTP_*`.

Une **route de test** est également générée sous forme de route groupée `app/routes/groups/email.ts` :

| Endpoint | Description |
|---|---|
| `POST /send` | Envoie un e-mail réel via `EmailService` (SMTP) |

Avec :
- `app/services/email.service.ts` — `EmailService.createTransporter()` + `sendEmailTemplate()` (rendu HTML via EJS)
- `app/templates/example.ejs` — template d'exemple utilisant `<%= name %>` et `<%= subject %>`
- `app/controllers/email.controller.ts` — `sendTestEmail` (`{ to, name }`)

```bash
# Envoyer un e-mail de test
curl -X POST http://127.0.0.1:3000/api/v1/email/send \
  -H "Content-Type: application/json" \
  -d '{"to": "destinataire@exemple.com", "name": "Alice"}'
```

### 📁 Configurer les uploads de fichiers

```bash
# Linux / macOS
express_multer
# Windows
Express-Multer
```

Installe `multer`, crée l'arborescence de stockage (`private/images`, `private/docs`, `private/files`), et génère un service d'upload avec :

| Endpoint | Description |
|---|---|
| `GET /api/v1/multer/image/:filename` | Sert un fichier image depuis `private/images` |
| `PUT /api/v1/multer/image/update` | Upload une image (multipart, champ `image`), renvoie l'URL |

Avec :
- `app/services/multer.service.ts` — `uploadImage` (jpeg/jpg/png/gif, 5 Mo), `uploadDocs` (pdf/doc/docx/xls/xlsx, 5 Mo), `uploadFiles` (mixte, 10 Mo)
- `app/controllers/multer.controller.ts` — `getImage` + `updateImage`
- `app/routes/groups/multer.ts` — route groupée montée sous `/api/v1/multer`

Validation de l'extension et de la taille (HTTP 400/413), nommage unique (timestamp + UUID), et stockage automatique `private/`.

### 📄 Configurer la génération de PDF

```bash
# Linux / macOS
express_pdf
# Windows
Express-Pdf
```

Installe `ejs` et `puppeteer`, crée le dossier `app/templates`, et génère un `PdfService` asynchrone qui rend des **templates EJS avec des données dynamiques** puis les convertit en PDF :

- `app/services/pdf.service.ts` — `PdfService.renderTemplate()` (rendu HTML via EJS), `generateFromTemplate()` (EJS → PDF), `generateFromHtml()` (HTML brut → PDF) et `save()` (sauvegarde dans `private/pdf`)
- `app/templates/invoice.ejs` — template de facture d'exemple (`<%= title %>`, `<%= client.name %>`, boucle `<% items.forEach(...) %>`, `<%= total %>`)
- `app/controllers/pdf.controller.ts` — `generatePdf` (renvoie le PDF en téléchargement) + `savePdf` (sauvegarde le fichier)
- `app/routes/groups/pdf.ts` — route groupée à monter sous `/api/v1/pdf`

Les variables `PDF_FORMAT` (défaut `A4`) et `PDF_DIR` (défaut `private/pdf`) sont ajoutées à `.env` et `.env.example`.

| Endpoint | Description |
|---|---|
| `POST /api/v1/pdf/generate` | Génère le PDF depuis un template EJS (ou du HTML brut) et le renvoie en téléchargement |
| `POST /api/v1/pdf/save` | Génère le PDF et l'enregistre dans `private/pdf`, renvoie le chemin |

```bash
# Générer un PDF depuis le template de facture (avec données dynamiques)
curl -X POST http://127.0.0.1:3000/api/v1/pdf/generate \
  -H "Content-Type: application/json" \
  -d '{
        "template": "invoice",
        "filename": "facture-2026.pdf",
        "title": "Facture",
        "invoiceNumber": "FAC-2026-001",
        "date": "2026-08-06",
        "client": { "name": "Alice", "email": "alice@exemple.com" },
        "items": [ { "label": "Design", "quantity": 1, "price": 500 }, { "label": "Développement", "quantity": 3, "price": 80 } ],
        "total": 740
      }' --output facture.pdf
```

> 💡 Le champ `template` accepte aussi un **HTML brut** (qui commence par `<`) pour générer un PDF sans passer par EJS. Pour monter la route groupée, ajoutez dans `app/routes/index.ts` : `import pdfRoutes from './groups/pdf.js';` puis `router.use('/pdf', pdfRoutes);`.

---

## 🧩 Architecture et modules

L'implémentation suit une **architecture modulaire en couches**, chaque couche ayant une responsabilité unique :

```
 Terminal / Shell de l'utilisateur
      │      (~/.bashrc | ~/.zshrc | $PROFILE)
      ▼
┌────────────────────────────┐
│ index.sh / index.zsh /     │  Point d'entrée — charge tous les modules
│ index.ps1                  │
└────────────┬───────────────┘
             ▼
┌────────────────────────────┐
│  Modules thématiques       │  create-new-project.sh/.zsh/.ps1
│                            │  setup-database.sh/.zsh (Linux/macOS)
│                            │  setup-auth.sh/.zsh/.ps1
│                            │  setup-mailer.sh/.zsh/.ps1
│                            │  setup-multer.sh/.zsh/.ps1
│                            │  setup-pdf.sh/.zsh/.ps1
└────────────┬───────────────┘
             ▼
        Projet Express + TypeScript
        (npm init + templates générés)
```

- **`index.sh` / `index.zsh` / `index.ps1`** : source l'ensemble des modules situés dans son propre répertoire, quel que soit l'endroit où le projet a été copié.
- **Modules thématiques** : chacun expose les fonctions publiques d'un domaine (projet, base de données, auth, email, uploads) et est **autonome** (il ne dépend pas des autres modules).
- **macOS** expose les **mêmes noms de fonctions que Linux** (`new_express`, `express_database`, ...) — seule l'implémentation diffère (Zsh) et l'installation (`~/.zshrc`).
- **Windows** intègre la configuration de la base de données directement dans `New-Express` (pas de module séparé).

| Fichier (Linux / macOS / Windows) | Fonctions |
|---|---|
| `create-new-project.sh` / `.zsh` / `.ps1` | `new_express`, `new_express_project`, `create_express`, `create_express_project` / `New-Express`, `New-Express-Project`, `Create-Express`, `Create-Express-Project` |
| `setup-database.sh` / `.zsh` (Linux / macOS) | `express_database`, `setup_express_database` |
| `setup-auth.sh` / `.zsh` / `.ps1` | `express_auth`, `setup_express_auth` / `Express-Auth`, `Setup-Express-Auth` |
| `setup-mailer.sh` / `.zsh` / `.ps1` | `express_mailer`, `setup_express_mail` / `Express-Mailer`, `Setup-Express-Mail` |
| `setup-multer.sh` / `.zsh` / `.ps1` | `express_multer`, `setup_express_multer` / `Express-Multer`, `Setup-Express-Multer` |
| `setup-pdf.sh` / `.zsh` / `.ps1` | `express_pdf`, `setup_express_pdf` / `Express-Pdf`, `Setup-Express-Pdf` |

> 💡 Linux et macOS exposent en plus des alias « dash-case » : `new-express` ⇄ `new_express`, `express-database` ⇄ `express_database`, etc.

---

## 📂 Structure du projet

```
express-project-cli/
├── linux/                    # Implémentation Bash pour Linux
│   ├── index.sh              # Point d'entrée (charge tous les modules)
│   ├── create-new-project.sh # new_express, create_express, ...
│   ├── setup-database.sh     # express_database (Sequelize : MySQL/MariaDB/PostgreSQL · Mongoose : MongoDB)
│   ├── setup-auth.sh         # express_auth (bcrypt + jsonwebtoken)
│   ├── setup-mailer.sh       # express_mailer (nodemailer + EJS)
│   ├── setup-multer.sh       # express_multer (uploads de fichiers)
│   ├── setup-pdf.sh          # express_pdf (génération PDF via Puppeteer + EJS)
│   └── README.md             # Guide d'installation Linux
├── macos/                    # Implémentation Zsh pour macOS
│   ├── index.zsh             # Point d'entrée (charge tous les modules)
│   ├── create-new-project.zsh
│   ├── setup-database.zsh
│   ├── setup-auth.zsh
│   ├── setup-mailer.zsh
│   ├── setup-multer.zsh
│   ├── setup-pdf.zsh         # express_pdf (génération PDF via Puppeteer + EJS)
│   └── README.md             # Guide d'installation macOS
├── windows/                  # Implémentation PowerShell pour Windows
│   ├── index.ps1             # Point d'entrée (charge tous les modules)
│   ├── create-new-project.ps1
│   ├── setup-auth.ps1
│   ├── setup-mailer.ps1
│   ├── setup-multer.ps1
│   ├── setup-pdf.ps1         # Express-Pdf (génération PDF via Puppeteer + EJS)
│   └── README.md             # Guide d'installation Windows
└── README.md                 # Ce fichier
```

---

## 📖 Aide intégrée

Chaque fonction dispose d'une documentation intégrée, découvrable directement dans votre shell :

| Commande (Linux / macOS) | Commande (Windows) | Description |
|---|---|---|
| `type <fonction>` | `Get-Help <fonction>` | Affiche la définition / documentation d'une fonction |
| `declare -f <fonction>` | `Get-Command <fonction>` | Détails d'implémentation |

```bash
# Linux / macOS
type new_express
declare -f express_mailer
```

```powershell
# Windows
Get-Help New-Express
Get-Command Express-Auth
```

---

## 🧹 Désinstallation

### Linux

1. Supprimez la ligne d'import de `~/.bashrc` (ou `~/.zshrc`).
2. Supprimez le répertoire :

```bash
rm -rf ~/.config/alias/express-project-cli
```

### macOS

1. Supprimez la ligne d'import de `~/.zshrc`.
2. Supprimez le répertoire :

```bash
rm -rf ~/.config/alias/express-project-cli
```

### Windows

1. Supprimez la ligne d'import de `$PROFILE`.
2. Supprimez le répertoire :

```powershell
Remove-Item -Path "$HOME\.config\alias\express-project-cli" -Recurse -Force
```

---

## 🛟 Dépannage

| Symptôme | Solution |
|---|---|
| Les fonctions ne fonctionnent pas | Vérifiez le chemin dans la ligne d'import, puis rechargez : `source ~/.bashrc` (Linux) · `source ~/.zshrc` (macOS) · `. $PROFILE` (Windows) |
| `command not found: new_express` / `Get-Help` ne retourne rien | Les fonctions ne sont pas chargées : confirmez la présence de la ligne d'import correspondant à votre plateforme dans votre fichier de configuration |
| `node: command not found` | Installez Node.js 18+ et assurez-vous qu'il est disponible dans le `PATH` — macOS : `brew install node` |
| `package.json not found` | `express_database`, `express_auth`, `express_mailer`, `express_multer` et `express_pdf` doivent être exécutés à l'intérieur d'un projet Node.js (par exemple après `new_express`) |
| `SequelizeConnectionError` | Vérifiez que votre base de données SQL est démarrée et que les credentials dans `.env` sont corrects |
| `MongooseServerSelectionError` / `MongoNetworkError` | Vérifiez que MongoDB est démarré (`mongod`) et que `MONGO_URI` / `MONGO_DB_NAME` dans `.env` sont corrects |
| Le serveur ne démarre pas | Confirmez que les dépendances sont installées (`npm install`) puis lancez `npm run dev` ; vérifiez le contenu de `.env` |
| `Module not found: ...` | Un fichier de module est absent — réinstallez le dossier `linux/`, `macos/` ou `windows/` en entier |

---

## 🤝 Contribution

Les contributions sont les bienvenues ! Pour contribuer :

1. **Fork** le dépôt et créez une branche : `git checkout -b feature/ma-fonctionnalite`
2. **Implémentez** votre changement en respectant l'équivalence Linux/macOS/Windows existante
3. **Testez** vos scripts avant de soumettre
4. **Ouvrez une pull request** avec une description claire de vos modifications

Voir les [issues](https://github.com/raharison-joshue-agape/ps-express-aliases/issues) pour les tâches ouvertes.

---

## 📄 Licence

Ce projet est distribué sous licence open source. Vous pouvez l'utiliser, le modifier et le partager librement.

---

<div align="center">

**Fait avec ❤️ par [Joshué Agapé](https://github.com/raharison-joshue-agape)** — Star ⭐ sur [GitHub](https://github.com/raharison-joshue-agape/ps-express-aliases) si ce projet vous est utile !

</div>
