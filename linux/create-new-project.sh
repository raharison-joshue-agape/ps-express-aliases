#!/usr/bin/env bash

new_express() {
    local project_name="$1"

    if [[ -z "$project_name" ]]; then
        read -r -p "Project name " project_name
    fi

    mkdir -p "$project_name" && cd "$project_name" || return 1

    echo "Initializing Node project"
    npm init

    echo ""
    echo "--- Database Selection ---"
    echo "1. MySQL / MariaDB"
    echo "2. PostgreSQL"
    echo ""
    read -r -p "Enter your choice [1-2] " db_choice

    case "$db_choice" in
        1)
            echo "Installing dependencies (Production)"
            npm install dotenv express merge-yaml swagger-ui-express yamljs cors express-session cookie-parser express-basic-auth sequelize mysql2
            cat > ".env" <<'EOF'
PORT=3000
NODE_ENV=development

SESSION_SECRET=session-secret-key
SWAGGER_USER=swagger_user
SWAGGER_PASSWORD=swagger_password

DB_NAME=database_name
DB_USER=root
DB_PASSWORD=database_password
DB_HOST=localhost
DB_PORT=3306
DIALECT=mysql
EOF
            cp ".env" ".env.example"
            ;;
        2)
            echo "Installing dependencies (Production)"
            npm install dotenv express merge-yaml swagger-ui-express yamljs cors express-session cookie-parser express-basic-auth sequelize pg pg-hstore
            cat > ".env" <<'EOF'
PORT=3000
NODE_ENV=development

SESSION_SECRET=session-secret-key
SWAGGER_USER=swagger_user
SWAGGER_PASSWORD=swagger_password

DB_NAME=database_name
DB_USER=postgres
DB_PASSWORD=database_password
DB_HOST=localhost
DB_PORT=5432
DIALECT=postgres
EOF
            cp ".env" ".env.example"
            ;;
        *)
            echo "Invalid choice. Using PostgreSQL by default."
            npm install dotenv express merge-yaml swagger-ui-express yamljs cors express-session cookie-parser express-basic-auth sequelize pg pg-hstore
            cat > ".env" <<'EOF'
PORT=3000
NODE_ENV=development

SESSION_SECRET=session-secret-key
SWAGGER_USER=swagger_user
SWAGGER_PASSWORD=swagger_password

DB_NAME=database_name
DB_USER=postgres
DB_PASSWORD=database_password
DB_HOST=localhost
DB_PORT=5432
DIALECT=postgres
EOF
            cp ".env" ".env.example"
            ;;
    esac

    echo "Installing dependencies (Development)"
    npm install -D @types/express @types/jest @types/node @types/supertest @types/swagger-ui-express @types/yamljs copyfiles jest prettier rimraf supertest ts-jest ts-node-dev tsx typescript@^5.9.3 @types/cors @types/express-session @types/cookie-parser @types/validator sequelize-cli

    for d in app/controllers app/repositories app/routes/v1 app/services configs database/models database/migrations database/seeders tests docs; do
        mkdir -p "$d"
    done

    cat > "tsconfig.json" <<'EOF'
{
    "compilerOptions": {
        "rootDir": ".",
        "outDir": "./dist",

        "module": "NodeNext",
        "moduleResolution": "NodeNext",
        "target": "ESNext",

        "types": ["node", "jest"],

        "strict": true,
        "esModuleInterop": true,
        "skipLibCheck": true,

        "noUncheckedIndexedAccess": true,
        "verbatimModuleSyntax": true,
        "isolatedModules": true,
        "forceConsistentCasingInFileNames": true
    },
    "include": [
        "main.ts",
        "app/**/*.ts",
        "configs/**/*.ts",
        "database/**/*.ts",
        "tests/**/*.ts"
    ]
}
EOF

    cat > "main.ts" <<'EOF'
import express, { type Request, type Response, type Application } from 'express';
import swaggerUi from 'swagger-ui-express';
import YAML from 'yamljs';
import path from 'path';
import fs from 'fs';
import cors from 'cors';
import session from 'express-session';
import cookieParser from 'cookie-parser';
import { fileURLToPath } from 'url';
import routes from './app/routes/index.js';
import basicAuth from 'express-basic-auth';
import { config } from './configs/env.js';

const app: Application = express();

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

const docsDir = path.join(__dirname, 'docs');
let swaggerDocument: any = {};

if (fs.existsSync(docsDir)) {
    const files = fs
        .readdirSync(docsDir)
        .filter((file) => file.endsWith('.yaml') || file.endsWith('.yml'));

    const yamlContents = files.map((file) => {
        return YAML.load(path.join(docsDir, file));
    });

    swaggerDocument = Object.assign({}, ...yamlContents);

    swaggerDocument.paths = Object.assign(
        {},
        ...yamlContents.map((doc) => doc.paths),
    );
    swaggerDocument.components = Object.assign(
        {},
        ...yamlContents.map((doc) => doc.components),
    );
}

app.use(
    cors({
        origin: true,
        allowedHeaders: ['Content-Type', 'Authorization'],
        methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
        preflightContinue: false,
        optionsSuccessStatus: 200,
        credentials: true,
    }),
);

app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(cookieParser());

app.use(
    session({
        secret: config.sessionSecret,
        resave: false,
        saveUninitialized: true,
        cookie: {
            secure: config.nodeEnv === 'production',
            httpOnly: true,
            maxAge: 24 * 60 * 60 * 1000,
        },
    }),
);

app.use(
    '/api-docs',
    basicAuth({ users: { [config.swaggerUser]: config.swaggerPassword }, challenge: true, realm: 'Swagger Docs' }),
    swaggerUi.serve,
    swaggerUi.setup(swaggerDocument),
);

app.get('/', (req: Request, res: Response) => {
    res.send({ message: 'Bienvenue sur mon API en TypeScript !' });
});

app.use('/api', routes);

app.listen(config.port, () => {
    console.log(`Serveur : http://localhost:${config.port}`);
    console.log(`Documentation : http://localhost:${config.port}/api-docs`);
});
EOF

    cat > "jest.config.cjs" <<'EOF'
/** @type {import('ts-jest').JestConfigWithTsJest} */
module.exports = {
    preset: 'ts-jest/presets/default-esm',
    testEnvironment: 'node',

    extensionsToTreatAsEsm: ['.ts'],

    moduleFileExtensions: ['ts', 'tsx', 'js', 'jsx', 'json', 'node'],

    testPathIgnorePatterns: ['/node_modules/', '/dist/'],

    moduleNameMapper: {
        '^(\\.{1,2}/.*)\\.js$': '$1',
    },

    transform: {
        '^.+\\.ts$': [
            'ts-jest',
            {
                useESM: true,
            },
        ],
    },
};
EOF

    cat > ".gitignore" <<'EOF'
node_modules
dist
coverage
.env
*.log
.DS_Store
EOF

    cat > ".prettierrc" <<'EOF'
{
    "semi": true,
    "trailingComma": "all",
    "singleQuote": true,
    "printWidth": 80,
    "tabWidth": 4
}
EOF

    cat > ".prettierignore" <<'EOF'
node_modules
dist
package-lock.json
EOF

    cat > "configs/sequelize-cli.cjs" <<'EOF'
require('dotenv').config();

const dialect = process.env.DIALECT || 'postgres';
const defaultPort = dialect === 'mysql' ? 3306 : 5432;

module.exports = {
    development: {
        username: process.env.DB_USER || 'postgres',
        password: process.env.DB_PASSWORD || '',
        database: process.env.DB_NAME || 'database_name',
        host: process.env.DB_HOST || 'localhost',
        port: parseInt(process.env.DB_PORT || defaultPort, 10),
        dialect,
    },
    test: {
        username: process.env.DB_USER || 'postgres',
        password: process.env.DB_PASSWORD || '',
        database: process.env.DB_NAME ? `${process.env.DB_NAME}_test` : 'database_test',
        host: process.env.DB_HOST || 'localhost',
        port: parseInt(process.env.DB_PORT || defaultPort, 10),
        dialect,
        logging: false,
    },
    production: {
        username: process.env.DB_USER || 'postgres',
        password: process.env.DB_PASSWORD || '',
        database: process.env.DB_NAME ? `${process.env.DB_NAME}_prod` : 'database_prod',
        host: process.env.DB_HOST || 'localhost',
        port: parseInt(process.env.DB_PORT || defaultPort, 10),
        dialect,
        logging: false,
    },
};
EOF

    cat > "tests/index.ts" <<'EOF'
import express from 'express';
import routes from '../app/routes/index.js';

const app = express();
app.use(express.json());

app.use('/api', routes);

export default app;
EOF

    cat > "tests/user.test.ts" <<'EOF'
import request from 'supertest';
import app from './index.js';
import { sequelize } from '../database/models/index.js';

describe('User API Tests', () => {
    afterAll(async () => {
        await sequelize.close();
    });

    describe('GET /api/v1/users', () => {
        it('doit retourner la liste des utilisateurs (200)', async () => {
            const response = await request(app).get('/api/v1/users');

            expect(response.statusCode).toBe(200);
            expect(Array.isArray(response.body)).toBe(true);

            if (response.body.length > 0) {
                expect(response.body[0]).toHaveProperty('id');
                expect(response.body[0]).toHaveProperty('name');
                expect(response.body[0]).toHaveProperty('email');
            }
        });
    });

    describe('POST /api/v1/users', () => {
        const uniqueEmail = `test${Date.now()}@example.com`;

        it('doit créer un utilisateur avec succès (201)', async () => {
            const newUser = {
                name: 'Test User',
                email: uniqueEmail,
            };

            const response = await request(app)
                .post('/api/v1/users')
                .send(newUser);

            expect(response.statusCode).toBe(201);
            expect(response.body).toHaveProperty('id');
            expect(response.body.name).toBe(newUser.name);
            expect(response.body.email).toBe(newUser.email);
        });

        it("doit échouer si l'email est déjà utilisé (400)", async () => {
            const duplicateUser = {
                name: 'Autre Nom',
                email: uniqueEmail,
            };

            const response = await request(app)
                .post('/api/v1/users')
                .send(duplicateUser);

            expect(response.statusCode).toBe(400);
            expect(response.body).toHaveProperty('error');
        });

        it("doit échouer si le format de l'email est invalide (400)", async () => {
            const badUser = {
                name: 'Bad Email',
                email: 'pas-un-email',
            };

            const response = await request(app)
                .post('/api/v1/users')
                .send(badUser);

            expect(response.statusCode).toBe(400);
        });

        it('doit échouer si des champs requis sont manquants (400)', async () => {
            const incompleteUser = {
                name: 'Incomplet',
            };

            const response = await request(app)
                .post('/api/v1/users')
                .send(incompleteUser);

            expect(response.statusCode).toBe(400);
        });
    });
});
EOF

    cat > "docs/main.yaml" <<'EOF'
openapi: 3.0.0
info:
    title: Mon API Express TypeScript
    version: 1.0.0
    description: Documentation de mon API avec Swagger et YAML (PostgreSQL + Sequelize)

tags:
    - name: Users
      description: Gestion des utilisateurs

paths:
    # Route d'accueil
    /:
        get:
            summary: Retourne le message de bienvenue
            responses:
                '200':
                    description: Succès
                    content:
                        application/json:
                            schema:
                                type: object
                                properties:
                                    message:
                                        type: string
                                        example: Bienvenue sur mon API en TypeScript !

    # Route des utilisateurs
    /api/v1/users:
        get:
            summary: Retourne la liste des utilisateurs
            description: Récupère la liste complète des utilisateurs via le UserRepository.
            tags:
                - Users
            responses:
                '200':
                    description: Liste des utilisateurs récupérée avec succès
                    content:
                        application/json:
                            schema:
                                type: array
                                items:
                                    $ref: '#/components/schemas/User'
                '500':
                    $ref: '#/components/responses/ErrorResponse'

        post:
            summary: Créer un nouvel utilisateur
            description: Ajoute un nouvel utilisateur en base de données.
            tags:
                - Users
            requestBody:
                required: true
                content:
                    application/json:
                        schema:
                            $ref: '#/components/schemas/UserCreate'
            responses:
                '201':
                    description: Utilisateur créé avec succès
                    content:
                        application/json:
                            schema:
                                $ref: '#/components/schemas/User'
                '400':
                    description: Données invalides
                    content:
                        application/json:
                            schema:
                                $ref: '#/components/schemas/ErrorDetail'
                '500':
                    $ref: '#/components/responses/ErrorResponse'

components:
    schemas:
        # Modèle complet (Retourné par l'API)
        User:
            type: object
            properties:
                id:
                    type: integer
                    example: 1
                name:
                    type: string
                    example: Joshue Agape
                email:
                    type: string
                    format: email
                    example: joshue@example.com
                createdAt:
                    type: string
                    format: date-time
                updatedAt:
                    type: string
                    format: date-time

        # Modèle pour la création (Ce que l'on envoie dans le req.body)
        UserCreate:
            type: object
            required:
                - name
                - email
            properties:
                name:
                    type: string
                    example: Joshue Agape
                email:
                    type: string
                    format: email
                    example: joshue@example.com

        # Détail des erreurs
        ErrorDetail:
            type: object
            properties:
                error:
                    type: string
                    example: 'Validation error: Email must be unique'

    responses:
        ErrorResponse:
            description: Erreur interne du serveur
            content:
                application/json:
                    schema:
                        type: object
                        properties:
                            message:
                                type: string
                                example: Erreur serveur
EOF

    cat > "configs/env.ts" <<'EOF'
import dotenv from 'dotenv';

dotenv.config();

export const config = {
    port: process.env.PORT || 3000,
    nodeEnv: process.env.NODE_ENV || 'development',
    sessionSecret: process.env.SESSION_SECRET || 'session-secret-key',
    swaggerUser: process.env.SWAGGER_USER || 'admin',
    swaggerPassword: process.env.SWAGGER_PASSWORD || 'admin@2026',
    db: {
        name: process.env.DB_NAME || 'postgres',
        user: process.env.DB_USER || 'postgres',
        password: process.env.DB_PASSWORD || '',
        host: process.env.DB_HOST || 'localhost',
        port: parseInt(process.env.DB_PORT || '5432', 10),
        dialect: process.env.DIALECT || 'postgres',
    },
};
EOF

    cat > "app/controllers/user.controller.ts" <<'EOF'
import type { Request, Response } from 'express';
import UserRepository from '../repositories/UserRepository.js';

export class UserController {
    public async getAllUsers(_: Request, res: Response): Promise<void> {
        try {
            const users = await UserRepository.findAll();
            res.status(200).json(users);
        } catch (error: any) {
            console.error('Erreur GET Users:', error.message);
            res.status(500).json({
                message: 'Erreur serveur',
                details: error.message,
            });
        }
    }

    public async createUser(req: Request, res: Response) {
        try {
            const newUser = await UserRepository.create(req.body);
            res.status(201).json(newUser);
        } catch (error: any) {
            res.status(400).json({ error: error.message });
        }
    }
}

export const userController = new UserController();
EOF

    cat > "app/repositories/BaseRepository.ts" <<'EOF'
import { Model, type ModelStatic } from 'sequelize';

export abstract class BaseRepository<T extends Model> {
    protected model: ModelStatic<T>;

    constructor(model: ModelStatic<T>) {
        this.model = model;
    }

    async findAll(): Promise<T[]> {
        return await this.model.findAll();
    }

    async findById(id: number): Promise<T | null> {
        return await this.model.findByPk(id);
    }

    async create(data: any): Promise<T> {
        return await this.model.create(data);
    }

    async update(id: number, data: Partial<any>): Promise<[number]> {
        return await this.model.update(data, {
            where: { id } as any,
        });
    }

    async delete(id: number): Promise<number> {
        return await this.model.destroy({
            where: { id } as any,
        });
    }
}
EOF

    cat > "app/repositories/UserRepository.ts" <<'EOF'
import { BaseRepository } from './BaseRepository.js';
import db from '../../database/models/index.js';

type UserInstance = InstanceType<typeof db.User>;

export class UserRepository extends BaseRepository<UserInstance> {
    constructor() {
        super(db.User);
    }

    async findByEmail(email: string): Promise<UserInstance | null> {
        return await this.model.findOne({
            where: { email },
        });
    }
}

export default new UserRepository();
EOF

    cat > "app/routes/v1/user.ts" <<'EOF'
import { Router } from 'express';
import { userController } from '../../controllers/user.controller.js';

const router = Router();

router.get('/users', userController.getAllUsers);
router.post('/users', userController.createUser);

export default router;
EOF

    cat > "app/routes/index.ts" <<'EOF'
import { Router } from 'express';
import v1Routes from './v1/user.js';

const router = Router();

router.use('/v1', v1Routes);

export default router;
EOF

    cat > "configs/database.ts" <<'EOF'
import { config as env } from './env.js';
import type { Dialect } from 'sequelize';

const databaseConfig = {
    development: {
        username: env.db.user,
        password: env.db.password,
        database: env.db.name,
        host: env.db.host,
        port: env.db.port,
        dialect: env.db.dialect as Dialect,
    },
    test: {
        username: env.db.user,
        password: env.db.password,
        database: 'database_test',
        host: env.db.host,
        port: env.db.port,
        dialect: env.db.dialect as Dialect,
        logging: false,
    },
    production: {
        username: env.db.user,
        password: env.db.password,
        database: 'database_prod',
        host: env.db.host,
        port: env.db.port,
        dialect: env.db.dialect as Dialect,
        logging: false,
    },
};

export default databaseConfig;
EOF

    cat > "database/migrations/1-create-user.ts" <<'EOF'
import { DataTypes, type QueryInterface } from 'sequelize';

/** @type {import('sequelize-cli').Migration} */
export async function up(queryInterface: QueryInterface) {
    await queryInterface.createTable('Users', {
        id: {
            allowNull: false,
            autoIncrement: true,
            primaryKey: true,
            type: DataTypes.INTEGER,
        },
        name: {
            type: DataTypes.STRING,
            allowNull: false,
        },
        email: {
            type: DataTypes.STRING,
            unique: true,
            allowNull: false,
        },
        createdAt: {
            allowNull: false,
            type: DataTypes.DATE,
            defaultValue: new Date(),
        },
        updatedAt: {
            allowNull: false,
            type: DataTypes.DATE,
            defaultValue: new Date(),
        },
    });
}

export async function down(queryInterface: QueryInterface) {
    await queryInterface.dropTable('Users');
}

export default { up, down };
EOF

    cat > "database/models/index.ts" <<'EOF'
import { Sequelize, DataTypes } from 'sequelize';
import databaseConfig from '../../configs/database.js';
import { config as envConfig } from '../../configs/env.js';
import defineUser from './user.js';

const env = envConfig.nodeEnv || 'development';
const config = databaseConfig[env as keyof typeof databaseConfig];

const sequelize = new Sequelize(
    config.database,
    config.username,
    config.password,
    config,
);

const User = defineUser(sequelize, DataTypes);

const db = { User, sequelize, Sequelize };

export { sequelize, Sequelize };
export default db;
EOF

    cat > "database/models/user.ts" <<'EOF'
import { Model, DataTypes } from 'sequelize';
import type {
    Sequelize,
    CreationOptional,
    InferAttributes,
    InferCreationAttributes,
} from 'sequelize';

export default (sequelize: Sequelize, dataTypes: typeof DataTypes) => {
    class User extends Model<
        InferAttributes<User>,
        InferCreationAttributes<User>
    > {
        declare id: CreationOptional<number>;
        declare name: string;
        declare email: string;
        declare createdAt: CreationOptional<Date>;
        declare updatedAt: CreationOptional<Date>;
    }

    User.init(
        {
            id: {
                type: dataTypes.INTEGER,
                autoIncrement: true,
                primaryKey: true,
            },
            name: {
                type: dataTypes.STRING,
                allowNull: false,
            },
            email: {
                type: dataTypes.STRING,
                allowNull: false,
                unique: true,
                validate: { isEmail: true },
            },
            createdAt: dataTypes.DATE,
            updatedAt: dataTypes.DATE,
        },
        {
            sequelize,
            modelName: 'User',
        },
    );

    return User;
};
EOF

    cat > "database/seeders/user.ts" <<'EOF'
import type { QueryInterface } from 'sequelize';

export async function up(queryInterface: QueryInterface) {
    await queryInterface.bulkInsert(
        'Users',
        [
            {
                name: 'John Doe',
                email: 'john@example.com',
                createdAt: new Date(),
                updatedAt: new Date(),
            },
            {
                name: 'Jane Smith',
                email: 'jane@example.com',
                createdAt: new Date(),
                updatedAt: new Date(),
            },
        ],
        {},
    );
}

export async function down(queryInterface: QueryInterface) {
    await queryInterface.bulkDelete('Users', {}, {});
}

export default { up, down };
EOF

    npm pkg set main="main.ts"
    npm pkg set type="module"
    npm pkg set scripts.dev="tsx watch main.ts"
    npm pkg set scripts.clean="rimraf dist"
    npm pkg set scripts.build="npm run clean && npx tsc && npx copyfiles -u 0 docs/*.yaml dist/"
    npm pkg set scripts.start="node dist/main.js"
    npm pkg set scripts.format="prettier --write ."
    npm pkg set scripts.check-format="prettier --check ."
    npm pkg set scripts.test="node --experimental-vm-modules node_modules/jest/bin/jest.js --forceExit"
    npm pkg set scripts.test:watch="npm test -- --watchAll"
    npm pkg set scripts.test:cov="npm test -- --coverage"
    npm pkg set scripts.db:create="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs db:create"
    npm pkg set scripts.db:drop="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs db:drop"
    npm pkg set scripts.db:migrate="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --migrations-path database/migrations db:migrate"
    npm pkg set scripts.db:migrate:fresh="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --migrations-path database/migrations db:migrate:undo"
    npm pkg set scripts.db:migrate:fresh:all="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --migrations-path database/migrations db:migrate:undo:all"
    npm pkg set scripts.db:seed="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --seeders-path database/seeders db:seed:all"
    npm pkg set scripts.db:seed:fresh="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --seeders-path database/seeders db:seed:undo"
    npm pkg set scripts.db:seed:fresh:all="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --seeders-path database/seeders db:seed:undo:all"
    cat > "README_SEQUELIZE.md" <<'EOF'
# Sequelize CLI Commands

This project uses Sequelize ORM (TypeScript). Here is a complete list of all useful commands for database management, migrations, seeds, and models.

---

## Database Management

### Create database:

```bash
npm run db:create
```

### Drop database:

```bash
npm run db:drop
```

---

## Migrations

### Run all pending migrations:

```bash
npm run db:migrate
```

### Undo last migration:

```bash
npm run db:migrate:fresh
```

### Undo all migrations (reset database):

```bash
npm run db:migrate:fresh:all
```

### Generate a new migration file:

```bash
npx tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --migrations-path database/migrations migration:generate --name add-column-to-users
```

---

## Models

### Generate a new model with migration:

```bash
npx tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --models-path database/models --migrations-path database/migrations model:generate --name User --attributes name:string,email:string
```

---

## Seeds

### Run all seed files:

```bash
npm run db:seed
```

### Undo last seed:

```bash
npm run db:seed:fresh
```

### Undo all seeds:

```bash
npm run db:seed:fresh:all
```

### Generate a new seed file:

```bash
npx tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --seeders-path database/seeders seed:generate --name user_seeder
```
EOF

    echo "Formatting project code..."
    npm run format

    echo "Would you like to initialize Git? (Y/N)"
    read -r git_choice
    if [[ "${git_choice//[[:space:]]/}" =~ ^[Yy] ]]; then
        git init
        git add -A
        git commit -m "Initial commit"
    fi

    echo "Project setup done! Happy coding"
}

create_express() {
    new_express "$@"
}

new_express_project() {
    new_express "$@"
}

create_express_project() {
    new_express "$@"
}
