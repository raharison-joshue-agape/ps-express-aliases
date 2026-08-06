<div align="center">

# ⚡ Express Project Aliases — Linux

### Scaffold des projets **Express** + **TypeScript** complets directement depuis **Bash / Zsh**

Des fonctions courtes et mémorisables qui remplacent les longues séquences de configuration par une seule commande.

[![Bash](https://img.shields.io/badge/Bash-4%2B-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)](https://www.gnu.org/software/bash/)
[![Linux](https://img.shields.io/badge/Linux-ready-FCC624?style=for-the-badge&logo=linux&logoColor=black)](https://www.kernel.org/)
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

```bash
new_express myapp          # scaffold un projet Express + TypeScript complet
express_database           # configure MySQL, MariaDB, PostgreSQL ou MongoDB
express_auth               # configure l'authentification JWT (bcrypt + jsonwebtoken)
express_mailer             # branche un service email (nodemailer + EJS)
express_multer             # ajoute les uploads de fichiers (images & documents)
express_pdf                # génère des PDF depuis des templates EJS (Puppeteer)
```

Les raccourcis sont organisés en modules thématiques chargés automatiquement depuis un **point d'entrée unique** : une seule ligne suffit dans votre profil. Chaque commande dispose également d'un alias « dash-case » (`new-express` ⇄ `new_express`), et la syntaxe est identique à celle de la [version Windows](../windows/README.md) (`new_express` ⇄ `New-Express`) et de la [version macOS](../macos/README.md).

---

## 🧰 Prérequis

| Exigence | Détail |
|---|---|
| **Système** | Toute distribution Linux récente (Debian, Ubuntu, Fedora, Arch, ...) |
| **Shell** | Bash 4+ ou Zsh |
| **Git** | Installé et disponible dans le `PATH` |
| **Node.js** | Node.js 18+ et `npm` disponibles dans le `PATH` (utilisés pour scaffolder chaque projet) |

---

## 📦 Installation

### 1. Copier le module dans votre répertoire de configuration

```bash
mkdir -p "$HOME/.config/alias"
cp -r linux "$HOME/.config/alias/express-project-cli/"
```

### 2. Détecter votre shell

```bash
echo $SHELL
```

- `/bin/bash` → votre profil est `~/.bashrc`
- `/bin/zsh` → votre profil est `~/.zshrc`

### 3. Ouvrir votre profil

```bash
nano ~/.bashrc
```

ou avec Visual Studio Code :

```bash
code ~/.bashrc
```

### 4. Importer les raccourcis

Ajoutez la ligne suivante à la fin de votre profil :

```bash
. "$HOME/.config/alias/express-project-cli/linux/index.sh"
```

`index.sh` est le point d'entrée. Il source (`source`) chaque module situé dans son propre répertoire, si bien que les raccourcis fonctionnent quel que soit l'endroit où le projet a été copié.

### 5. Recharger votre profil

```bash
source ~/.bashrc
```

---

## 🚀 Utilisation

Les raccourcis se comportent comme des commandes shell natives :

```bash
new_express myapp          # scaffold un nouveau projet Express + TypeScript
express_database           # configurer la base de données (Sequelize ou Mongoose)
express_auth               # configurer l'authentification JWT
express_mailer             # configurer l'envoi d'emails SMTP
express_multer             # configurer les uploads de fichiers
express_pdf                # configurer la génération de PDF
```

### 📦 Créer un projet

```bash
new_express myapp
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

### 🗄️ Configurer la base de données

```bash
express_database
```

À exécuter **à l'intérieur d'un projet Node.js** (`package.json` requis). Installe l'ORM et le driver choisi, puis propose quatre choix :

| Choix | Dialecte | Driver |
|---|---|---|
| 1 | MySQL | `mysql2` |
| 2 | MariaDB | `mariadb` |
| 3 | PostgreSQL (défaut) | `pg` + `pg-hstore` |
| 4 | MongoDB | `mongoose` |

**SQL** :

- Génère `configs/sequelize-cli.cjs` (environnements development / test / production) ainsi que les répertoires `database/models`, `database/migrations` et `database/seeders`.
- Ajoute les variables `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` et `DIALECT` à `.env` et `.env.example`.
- Configure les scripts npm `db:create`, `db:drop`, `db:migrate`, `db:migrate:fresh`, `db:migrate:fresh:all`, `db:seed`, `db:seed:fresh`, `db:seed:fresh:all`.
- Génère un `README_SEQUELIZE.md` récapitulant toutes les commandes Sequelize (migrations, modèles, seeders).

```bash
npm run db:create
npm run db:migrate
```

**MongoDB** :

- Génère `configs/database.ts` (connexion Mongoose) et `database/connect.ts`.
- Ajoute les variables `MONGO_URI` et `MONGO_DB_NAME` à `.env` et `.env.example`.
- Configure le script npm `db:connect` et génère un `README_MONGO.md`.

```bash
npm run db:connect
```

### 🔐 Configurer l'authentification

```bash
express_auth
```

À exécuter **à l'intérieur d'un projet Node.js**. Installe `bcrypt` et `jsonwebtoken`, crée les dossiers `app/services` et `app/middlewares`, et génère :

- `app/services/auth.service.ts` — `PasswordService` (hash/compare bcrypt, 10 rounds) et `JwtService` (`accessToken` 15 min, `refreshToken` 1 jour ou 7 jours si « remember me »)
- `app/middlewares/auth.middleware.ts` — `authMiddleware` (en-tête `Bearer`, codes d'erreur structurés `AUTH_HEADER_MISSING`, `TOKEN_EXPIRED`, `INVALID_TOKEN`, ...)

La variable `CLIENT_SECRET` est ajoutée à `.env` et `.env.example`. Protégez vos routes avec `authMiddleware`.

### 📧 Configurer le service email

```bash
express_mailer
```

À exécuter **à l'intérieur d'un projet Node.js**. Installe `nodemailer` et `ejs`, crée le dossier `app/templates`, et génère un `EmailService` asynchrone ainsi que les réglages `SMTP_*` requis (ajoutés à `.env` et `.env.example`).

Une **API de test** est également générée sous forme de route groupée `app/routes/groups/email.ts` :

| Endpoint | Description |
|---|---|
| `POST /send` | Envoie un e-mail réel via `EmailService` (SMTP) |

Avec :
- `app/services/email.service.ts` — `EmailService.createTransporter()` + `sendEmailTemplate()` (rendu HTML via EJS)
- `app/templates/example.ejs` — template d'exemple utilisant `<%= name %>` et `<%= subject %>`
- `app/controllers/email.controller.ts` — `sendTestEmail` (`{ to, name }`)

```bash
# Envoyer un e-mail de test
curl -X POST "http://127.0.0.1:3000/api/v1/email/send" \
  -H "Content-Type: application/json" \
  -d '{"to": "destinataire@exemple.com", "name": "Alice"}'
```

### 📁 Configurer les uploads de fichiers

```bash
express_multer
```

À exécuter **à l'intérieur d'un projet Node.js**. Installe `multer`, crée l'arborescence de stockage (`private/images`, `private/docs`, `private/files`), et génère un service d'upload avec validation taille/extension et noms de fichiers uniques (timestamp + UUID).

- `app/services/multer.service.ts` — `uploadImage` (jpeg/jpg/png/gif, 5 Mo), `uploadDocs` (pdf/doc/docx/xls/xlsx, 5 Mo), `uploadFiles` (mixte, 10 Mo)
- `app/controllers/multer.controller.ts` — `getImage` + `updateImage`
- `app/routes/groups/multer.ts` — route groupée montée sous `/api/v1/multer`

| Endpoint | Description |
|---|---|
| `GET /api/v1/multer/image/:filename` | Sert un fichier image depuis `private/images` |
| `PUT /api/v1/multer/image/update` | Upload une image (multipart, champ `image`), renvoie l'URL |

### 📄 Configurer la génération de PDF

```bash
express_pdf
```

À exécuter **à l'intérieur d'un projet Node.js**. Installe `ejs` et `puppeteer`, crée le dossier `app/templates`, et génère un `PdfService` asynchrone qui rend des **templates EJS avec des données dynamiques** puis les convertit en PDF :

- `app/services/pdf.service.ts` — `PdfService.renderTemplate()` (rendu HTML via EJS), `generateFromTemplate()` (EJS → PDF), `generateFromHtml()` (HTML brut → PDF) et `save()` (sauvegarde dans `private/pdf`)
- `app/templates/invoice.ejs` — template de facture d'exemple (`<%= title %>`, `<%= client.name %>`, boucle `<% items.forEach(...) %>`, `<%= total %>`)
- `app/controllers/pdf.controller.ts` — `generatePdf` (renvoie le PDF en téléchargement) + `savePdf` (sauvegarde le fichier)
- `app/routes/groups/pdf.ts` — route groupée à monter sous `/api/v1/pdf`

Les variables `PDF_FORMAT` (défaut `A4`) et `PDF_DIR` (défaut `private/pdf`) sont ajoutées à `.env` et `.env.example`, et `private` est ajouté au `.gitignore`.

| Endpoint | Description |
|---|---|
| `POST /api/v1/pdf/generate` | Génère le PDF depuis un template EJS (ou du HTML brut) et le renvoie en téléchargement |
| `POST /api/v1/pdf/save` | Génère le PDF et l'enregistre dans `private/pdf`, renvoie le chemin |

```bash
# Générer un PDF depuis le template de facture (avec données dynamiques)
curl -X POST "http://127.0.0.1:3000/api/v1/pdf/generate" \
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

## 📖 Aide intégrée

| Commande | Description |
|---|---|
| `type <fonction>` | Affiche le corps de la fonction (définition complète) |
| `grep '^# ' index.sh` | Liste les raccourcis disponibles et leur syntaxe (entête commentée du point d'entrée) |

```bash
type new_express
grep -E '^#\s+(new_|express_)' "$HOME/.config/alias/express-project-cli/linux/index.sh"
```

---

## 🧹 Désinstallation

1. Supprimez la ligne d'import de `~/.bashrc` (ou `~/.zshrc`) :

```bash
sed -i '/express-project-cli\/linux\/index.sh/d' ~/.bashrc
```

2. Supprimez le répertoire :

```bash
rm -rf "$HOME/.config/alias/express-project-cli"
```

3. Rechargez votre profil :

```bash
source ~/.bashrc
```

---

## 🛟 Dépannage

| Symptôme | Solution |
|---|---|
| Les raccourcis sont indisponibles | Vérifiez la ligne d'import dans `~/.bashrc` (ou `~/.zshrc`), puis rechargez avec `source ~/.bashrc`. |
| `❌ node` ou `npm` n'est pas reconnu | Installez Node.js 18+ et assurez-vous qu'il est disponible dans le `PATH`. |
| `command not found` après ajout | L'import doit être ajouté **à la fin** du profil, dans une session **non interactive de connexion** (ou rechargez le profil). |
| `package.json not found` | `express_database`, `express_auth`, `express_mailer`, `express_multer` et `express_pdf` doivent être exécutés à l'intérieur d'un projet Node.js (par exemple après `new_express`). |

---

## 🤝 Contribution

Voir le [README du dépôt](../README.md#-contribution) pour les consignes de contribution, ou [ouvrir une issue](https://github.com/raharison-joshue-agape/ps-express-aliases/issues).
