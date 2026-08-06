<div align="center">

# ⚡ Express Project Aliases — Windows

### Scaffold des projets **Express** + **TypeScript** complets directement depuis **PowerShell**

Des fonctions courtes et mémorisables qui remplacent les longues séquences de configuration par une seule commande.

[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?style=for-the-badge&logo=powershell&logoColor=white)](https://learn.microsoft.com/powershell/)
[![Windows](https://img.shields.io/badge/Windows-ready-0078D6?style=for-the-badge&logo=windows&logoColor=white)](https://www.microsoft.com/windows)
[![Node.js](https://img.shields.io/badge/Node.js-18%2B-339933?style=for-the-badge&logo=nodedotjs&logoColor=white)](https://nodejs.org/)
[![Express](https://img.shields.io/badge/Express-TypeScript-000000?style=for-the-badge&logo=express&logoColor=white)](https://expressjs.com/)

</div>

---

## 📑 Table des matières

- [✨ Aperçu](#-aperçu)
- [🧰 Prérequis](#-prérequis)
- [📦 Installation](#-installation)
- [🚀 Utilisation](#-utilisation)
- [📖 Aide intégrée](#-aide-intégrée)
- [🧹 Désinstallation](#-désinstallation)
- [🛟 Dépannage](#-dépannage)
- [🤝 Contribution](#-contribution)

---

## ✨ Aperçu

Au lieu de taper de longues commandes de configuration répétitives, vous utilisez des fonctions courtes qui scaffoldent un projet Express complet et **100 % TypeScript** en quelques secondes :

```powershell
New-Express myapp        # scaffold un projet Express + TypeScript complet
Express-Auth             # configure l'authentification JWT (bcrypt + jsonwebtoken)
Express-Mailer           # branche un service email (nodemailer + EJS)
Express-Multer           # ajoute les uploads de fichiers (images & documents)
Express-Pdf              # génère des PDF depuis des templates EJS (Puppeteer)
```

Les raccourcis sont organisés en modules thématiques chargés automatiquement depuis un **point d'entrée unique** : une seule ligne suffit dans votre profil PowerShell. Chaque fonction dispose d'une aide commentée (`Get-Help`), et la syntaxe est identique à celle de la [version Linux](../linux/README.md) et de la [version macOS](../macos/README.md) (`New-Express` ⇄ `new_express`).

---

## 🧰 Prérequis

| Exigence | Détail |
|---|---|
| **Système** | Windows 10 ou 11 |
| **Shell** | Windows PowerShell 5.1+ ou PowerShell 7 |
| **Git** | [Git for Windows](https://git-scm.com/download/win) installé et disponible dans le `PATH` |
| **Node.js** | Node.js 18+ et `npm` disponibles dans le `PATH` (utilisés pour scaffolder chaque projet) |

---

## 📦 Installation

### 1. Copier le module dans votre répertoire de configuration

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
notepad $PROFILE
```

ou avec Visual Studio Code :

```powershell
code $PROFILE
```

### 4. Importer les raccourcis

Ajoutez la ligne suivante à votre profil :

```powershell
. "$HOME\.config\alias\express-project-cli\windows\index.ps1"
```

`index.ps1` est le point d'entrée. Il source (`dot-source`) chaque module situé dans son propre répertoire, si bien que les raccourcis fonctionnent quel que soit l'endroit où le projet a été copié.

### 5. Recharger votre profil

```powershell
. $PROFILE
```

---

## 🚀 Utilisation

Les raccourcis se comportent comme des commandes PowerShell natives :

```powershell
New-Express myapp        # scaffold un nouveau projet Express + TypeScript
Express-Auth             # configurer l'authentification JWT
Express-Mailer           # configurer l'envoi d'emails SMTP
Express-Multer           # configurer les uploads de fichiers
Express-Pdf              # configurer la génération de PDF
Get-Help New-Express     # afficher les paramètres et exemples
```

### 📦 Créer un projet

```powershell
New-Express myapp
```

Initialise le projet Node (`npm init -y`), installe les dépendances, et génère l'arborescence TypeScript complète (`app.ts`, `main.ts`, `app/routes/v1/...`, `app/controllers`, `app/repositories`, `app/services`, `configs/`, `database/`, `tests/`, `docs/`, `tsconfig.json`, `jest.config.cjs`, `.env`, `.env.example`, `.prettierrc`).

Au moment du scaffold, une **sélection interactive de la base de données** est proposée :

| Choix | Dialecte | Driver |
|---|---|---|
| 1 | MySQL / MariaDB | `mysql2` |
| 2 | PostgreSQL (défaut) | `pg` + `pg-hstore` |
| 3 | MongoDB | `mongoose` |

- **SQL** : Sequelize est initialisé avec migrations et seeders, plus les scripts npm `db:create`, `db:migrate`, `db:seed`, etc.
- **MongoDB** : Mongoose est initialisé avec modèles, `BaseRepository`, les variables `MONGO_URI` / `MONGO_DB_NAME` et le script npm `db:connect`.
- Les tests Jest (`tests/user.test.ts`) et la documentation Swagger (`docs/main.yaml`, servie sur `/api-docs` sous authentification basique) sont inclus.
- L'initialisation Git est proposée à la fin (commit initial).

> 💡 Le nom du projet est optionnel : laissez vide pour le saisir interactivement.

### 🔐 Configurer l'authentification

```powershell
Express-Auth
```

Installe `bcrypt` et `jsonwebtoken`, crée les dossiers `app/services` et `app/middlewares`, et génère :

- `app/services/auth.service.ts` — `PasswordService` (hash/compare bcrypt, 10 rounds) et `JwtService` (`accessToken` 15 min, `refreshToken` 1 jour ou 7 jours si « remember me »)
- `app/middlewares/auth.middleware.ts` — `authMiddleware` (en-tête `Bearer`, codes d'erreur structurés `AUTH_HEADER_MISSING`, `TOKEN_EXPIRED`, `INVALID_TOKEN`, ...)

La variable `CLIENT_SECRET` est ajoutée à `.env` et `.env.example`. Protégez vos routes avec `authMiddleware`.

### 📧 Configurer le service email

```powershell
Express-Mailer
```

Installe `nodemailer` et `ejs`, crée le dossier `app/templates`, et génère un `EmailService` asynchrone ainsi que les réglages `SMTP_*` requis (ajoutés à `.env` et `.env.example`).

Une **API de test** est également générée sous forme de route groupée `app/routes/groups/email.ts` :

| Endpoint | Description |
|---|---|
| `POST /send` | Envoie un e-mail réel via `EmailService` (SMTP) |

Avec :
- `app/services/email.service.ts` — `EmailService.createTransporter()` + `sendEmailTemplate()` (rendu HTML via EJS)
- `app/templates/example.ejs` — template d'exemple utilisant `<%= name %>` et `<%= subject %>`
- `app/controllers/email.controller.ts` — `sendTestEmail` (`{ to, name }`)

```powershell
# Envoyer un e-mail de test
Invoke-RestMethod -Method Post -Uri "http://127.0.0.1:3000/api/v1/email/send" `
  -ContentType "application/json" `
  -Body '{"to": "destinataire@exemple.com", "name": "Alice"}'
```

### 📁 Configurer les uploads de fichiers

```powershell
Express-Multer
```

Installe `multer`, crée l'arborescence de stockage (`private/images`, `private/docs`, `private/files`), et génère un service d'upload avec validation taille/extension et noms de fichiers uniques (timestamp + UUID).

- `app/services/multer.service.ts` — `uploadImage` (jpeg/jpg/png/gif, 5 Mo), `uploadDocs` (pdf/doc/docx/xls/xlsx, 5 Mo), `uploadFiles` (mixte, 10 Mo)
- `app/controllers/multer.controller.ts` — `getImage` + `updateImage`
- `app/routes/groups/multer.ts` — route groupée montée sous `/api/v1/multer`

| Endpoint | Description |
|---|---|
| `GET /api/v1/multer/image/:filename` | Sert un fichier image depuis `private/images` |
| `PUT /api/v1/multer/image/update` | Upload une image (multipart, champ `image`), renvoie l'URL |

### 📄 Configurer la génération de PDF

```powershell
Express-Pdf
```

Installe `ejs` et `puppeteer`, crée le dossier `app/templates`, et génère un `PdfService` asynchrone qui rend des **templates EJS avec des données dynamiques** puis les convertit en PDF :

- `app/services/pdf.service.ts` — `PdfService.renderTemplate()` (rendu HTML via EJS), `generateFromTemplate()` (EJS → PDF), `generateFromHtml()` (HTML brut → PDF) et `save()` (sauvegarde dans `private/pdf`)
- `app/templates/invoice.ejs` — template de facture d'exemple (`<%= title %>`, `<%= client.name %>`, boucle `<% items.forEach(...) %>`, `<%= total %>`)
- `app/controllers/pdf.controller.ts` — `generatePdf` (renvoie le PDF en téléchargement) + `savePdf` (sauvegarde le fichier)
- `app/routes/groups/pdf.ts` — route groupée à monter sous `/api/v1/pdf`

Les variables `PDF_FORMAT` (défaut `A4`) et `PDF_DIR` (défaut `private/pdf`) sont ajoutées à `.env` et `.env.example`, et `private` est ajouté au `.gitignore`.

| Endpoint | Description |
|---|---|
| `POST /api/v1/pdf/generate` | Génère le PDF depuis un template EJS (ou du HTML brut) et le renvoie en téléchargement |
| `POST /api/v1/pdf/save` | Génère le PDF et l'enregistre dans `private/pdf`, renvoie le chemin |

```powershell
# Générer un PDF depuis le template de facture (avec données dynamiques)
Invoke-WebRequest -Method Post -Uri "http://127.0.0.1:3000/api/v1/pdf/generate" `
  -ContentType "application/json" `
  -Body '{"template":"invoice","filename":"facture-2026.pdf","title":"Facture","invoiceNumber":"FAC-2026-001","date":"2026-08-06","client":{"name":"Alice","email":"alice@exemple.com"},"items":[{"label":"Design","quantity":1,"price":500},{"label":"Développement","quantity":3,"price":80}],"total":740}' `
  -OutFile "facture.pdf"
```

> 💡 Le champ `template` accepte aussi un **HTML brut** (qui commence par `<`) pour générer un PDF sans passer par EJS. Pour monter la route groupée, ajoutez dans `app/routes/index.ts` : `import pdfRoutes from './groups/pdf.js';` puis `router.use('/pdf', pdfRoutes);`.

---

## 📖 Aide intégrée

| Commande | Description |
|---|---|
| `Get-Help <fonction>` | Documentation commentée de n'importe quel raccourci (paramètres, exemples) |

```powershell
Get-Help New-Express
Get-Help Express-Mailer
```

---

## 🧹 Désinstallation

1. Supprimez la ligne d'import de `$PROFILE`.
2. Supprimez le répertoire :

```powershell
Remove-Item -Path "$HOME\.config\alias\express-project-cli" -Recurse -Force
```

---

## 🛟 Dépannage

| Symptôme | Solution |
|---|---|
| Les raccourcis sont indisponibles | Vérifiez le chemin d'import dans `$PROFILE`, puis rechargez avec `. $PROFILE`. |
| `❌ node` ou `npm` n'est pas reconnu | Installez Node.js 18+ et assurez-vous qu'il est disponible dans le `PATH`. |
| Profil introuvable | Vérifiez que `$PROFILE` existe avec `Test-Path $PROFILE`, en le créant si nécessaire. |
| `package.json not found` | `Express-Auth`, `Express-Mailer`, `Express-Multer` et `Express-Pdf` doivent être exécutés à l'intérieur d'un projet Node.js (par exemple après `New-Express`). |

---

## 🤝 Contribution

Voir le [README du dépôt](../README.md#-contribution) pour les consignes de contribution, ou [ouvrir une issue](https://github.com/raharison-joshue-agape/ps-express-aliases/issues).
