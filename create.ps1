$express_project_tsconfig_contect = @'
    {
        "compilerOptions": {
            "rootDir": "./",
            "outDir": "./dist",
            "allowImportingTsExtensions": true,
            "noEmit": true,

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
        "ts-node": {
            "esm": true,
            "experimentalSpecifierResolution": "node"
        },
        "include": ["app/**/*.ts", "tests/**/*.ts"]
    }

'@

$express_project_main_content = @'
    import express, { type Request, type Response, Application } from 'express';
    import swaggerUi from 'swagger-ui-express';
    import YAML from 'yamljs';
    import path from 'path';
    import fs from 'fs';
    import cors from 'cors';
    import session from 'express-session';
    import cookieParser from 'cookie-parser';
    import { fileURLToPath } from 'url';
    import routes from './app/routes/index.ts';
    import basicAuth from 'express-basic-auth';
    import { config } from './configs/env.ts';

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
                maxAge: 24 * 60 * 60 * 1000, // 24 heures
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

'@

$express_project_jest_config_content = @'
    const { createDefaultPreset } = require('ts-jest');

    const tsJestTransformCfg = createDefaultPreset().transform;

    /** @type {import('ts-jest').JestConfigWithTsJest} */
    module.exports = {
        preset: 'ts-jest/presets/default-esm',
        testEnvironment: 'node',

        extensionsToTreatAsEsm: ['.ts'],

        moduleNameMapper: {
            '^(\\.{1,2}/.*)\\.ts$': '$1',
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
'@

$express_project_sequelizerc_content = @'
    const path = require('path');

    module.exports = {
    'config': path.resolve('configs', 'database.ts'),
    'models-path': path.resolve('database', 'models'),
    'seeders-path': path.resolve('database', 'seeders'),
    'migrations-path': path.resolve('database', 'migrations')
    };
'@

$express_project_prettierrc_content = @'
    {
        "semi": true,
        "trailingComma": "all",
        "singleQuote": true,
        "printWidth": 80,
        "tabWidth": 4
    }
'@

$express_project_prettierignore_contenct = @'
node_modules
dist
package-lock.json
'@

$express_project_env_example_mysql_content = @'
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
'@

$express_project_env_example_postgres_content = @'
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
'@

$express_project_tests_index_content = @'
import express from 'express';
import routes from '../app/routes/index.ts';

const app = express();
app.use(express.json());

app.use('/api', routes);

export default app;
'@

$express_project_tests_example_content = @'
import request from 'supertest';
import app from './index.ts';
import { sequelize } from '../database/models/index.ts';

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

'@

$express_project_docs_main_yaml_content = @'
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

'@

$express_project_database_migrations_user_content = @'
import { QueryInterface, DataTypes } from 'sequelize';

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
'@

$express_project_database_models_index_content = @'
import fs from 'fs';
import path from 'path';
import { fileURLToPath, pathToFileURL } from 'url';
import { Sequelize, DataTypes } from 'sequelize';
import databaseConfig from '../../configs/database.ts';
import { config as envConfig } from '../../configs/env.ts';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);
const basename = path.basename(__filename);

const env = envConfig.nodeEnv || 'development';
// @ts-ignore
const config = databaseConfig[env];

const db: any = {};

const sequelize = new Sequelize(
    config.database,
    config.username,
    config.password,
    config,
);

const files = fs.readdirSync(__dirname).filter((file) => {
    return (
        file.indexOf('.') !== 0 &&
        file !== basename &&
        (file.slice(-3) === '.ts' || file.slice(-3) === '.js') &&
        file.indexOf('.test.ts') === -1
    );
});

for (const file of files) {
    const filePath = path.join(__dirname, file);
    const fileUrl = pathToFileURL(filePath).href;

    const modelModule = await import(fileUrl);

    if (typeof modelModule.default === 'function') {
        const model = modelModule.default(sequelize, DataTypes);
        db[model.name] = model;
    }
}

Object.keys(db).forEach((modelName) => {
    if (db[modelName].associate) {
        db[modelName].associate(db);
    }
});

db.sequelize = sequelize;
db.Sequelize = Sequelize;

export { sequelize, Sequelize };
export default db;
'@

$express_project_database_models_user_content = @'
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
'@

$express_project_database_seeds_user_content = @'
import { QueryInterface } from 'sequelize';

export default {
    up: async (queryInterface: QueryInterface) => {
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
    },

    down: async (queryInterface: QueryInterface) => {
        await queryInterface.bulkDelete('Users', {}, {});
    },
};
'@

$express_project_configs_database_content = @'
import { config as env } from './env.ts';

const databaseConfig = {
    development: {
        username: env.db.user,
        password: env.db.password,
        database: env.db.name,
        host: env.db.host,
        port: env.db.port,
        dialect: env.db.dialect,
    },
    test: {
        username: env.db.user,
        password: env.db.password,
        database: 'database_test',
        host: env.db.host,
        port: env.db.port,
        dialect: env.db.dialect,
        logging: false,
    },
    production: {
        username: env.db.user,
        password: env.db.password,
        database: 'database_prod',
        host: env.db.host,
        port: env.db.port,
        dialect: env.db.dialect,
        logging: false,
    },
};

export default databaseConfig;
'@

$express_project_configs_env_content = @'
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
'@

$express_project_app_controllers_user_controller_content = @'
import type { Request, Response } from 'express';
import UserRepository from '../repositories/UserRepository.ts';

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
'@

$express_project_app_repositories_base_repository_content = @'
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
'@

$express_project_app_repository_user_repository_content = @'
import { BaseRepository } from './BaseRepository.ts';
import db from '../../database/models/index.ts';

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
'@

$express_project_app_routes_v1_user_content = @'
import { Router } from 'express';
import { userController } from '../../controllers/user.controller.ts';

const router = Router();

router.get('/users', userController.getAllUsers);
router.post('/users', userController.createUser);

export default router;
'@

$express_project_app_routes_index_content = @'
import { Router } from 'express';
import v1Routes from './v1/user.ts';

const router = Router();

router.use('/v1', v1Routes);

export default router;
'@

function New-Express {
    param(
        [string]$PROJECT_NAME
    )

    if (-not $PROJECT_NAME) {
        $PROJECT_NAME = Read-Host "Project name "
    }

    New-Item -ItemType Directory -Path $PROJECT_NAME -Force | Out-Null
    Set-Location $PROJECT_NAME
    
    Write-Host "Initializing Node project"
    npm init

    Write-Host "`n--- Database Selection ---" -ForegroundColor Cyan
    Write-Host "1. MySQL / MariaDB"
    Write-Host "2. PostgreSQL"

    $DB_CHOICE = Read-Host "`nEnter your choice [1-2]"

    switch ($DB_CHOICE) {
        "1" {
            Write-Host "Installing dependencies (Production)"
            npm install dotenv express merge-yaml swagger-ui-express yamljs cors express-session cookie-parser express-basic-auth sequelize mysql2
            Set-Content ".env" -Value $express_project_env_example_mysql_content -Encoding UTF8
            Set-Content ".env.example" -Value $express_project_env_example_mysql_content -Encoding UTF8
        }
        "2" {
            Write-Host "Installing dependencies (Production)"
            npm install dotenv express merge-yaml swagger-ui-express yamljs cors express-session cookie-parser express-basic-auth sequelize pg pg-hstore
            Set-Content ".env" -Value $express_project_env_example_postgres_content -Encoding UTF8
            Set-Content ".env.example" -Value $express_project_env_example_postgres_content -Encoding UTF8
        }
        default {
            Write-Host "Invalid choice. Using PostgreSQL by default."
            npm install dotenv express merge-yaml swagger-ui-express yamljs cors express-session cookie-parser express-basic-auth sequelize pg pg-hstore
            Set-Content ".env" -Value $express_project_env_example_postgres_content -Encoding UTF8
            Set-Content ".env.example" -Value $express_project_env_example_postgres_content -Encoding UTF8
        }
    }

    Write-Host "Installing dependencies (Development)"
    npm install -D @types/express @types/jest @types/node @types/supertest @types/swagger-ui-express @types/yamljs copyfiles jest prettier rimraf supertest ts-jest ts-node-dev tsx typescript @types/cors @types/express-session @types/cookie-parser @types/validator sequelize-cli

    $dirs = @(
        "app/controllers",
        "app/repositories",
        "app/routes/v1",
        "app/services",
        "configs",
        "tests",
        "docs"
    )
    foreach ($d in $dirs) { if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null } }
    
    Set-Content "tsconfig.json" -Value $express_project_tsconfig_contect -Encoding UTF8
    Set-Content "main.ts" -Value $express_project_main_content -Encoding UTF8
    Set-Content "jest.config.cjs" -Value $express_project_jest_config_content -Encoding UTF8
    Set-Content ".sequelizerc" -Value $express_project_sequelizerc_content -Encoding UTF8
    Set-Content ".prettierrc" -Value $express_project_prettierrc_content -Encoding UTF8
    Set-Content ".prettierignore" -Value $express_project_prettierignore_contenct -Encoding UTF8
    Set-Content "tests/index.ts" -Value $express_project_tests_index_content -Encoding UTF8
    Set-Content "tests/user.test.ts" -Value $express_project_tests_example_content -Encoding UTF8
    Set-Content "docs/main.yaml" -Value $express_project_docs_main_yaml_content -Encoding UTF8
    Set-Content "configs/env.ts" -Value $express_project_configs_env_content -Encoding UTF8
    Set-Content "app/controllers/user.controller.ts" -Value $express_project_app_controllers_user_controller_content -Encoding UTF8
    Set-Content "app/repositories/BaseRepository.ts" -Value $express_project_app_repositories_base_repository_content -Encoding UTF8
    Set-Content "app/repositories/UserRepository.ts" -Value $express_project_app_repository_user_repository_content -Encoding UTF8
    Set-Content "app/routes/v1/user.ts" -Value $express_project_app_routes_v1_user_content -Encoding UTF8
    Set-Content "app/routes/index.ts" -Value $express_project_app_routes_index_content -Encoding UTF8

    npx sequelize-cli init

    Remove-Item "database/models/index.js" -Force -ErrorAction SilentlyContinue
    Set-Content "configs/database.ts" -Value $express_project_configs_database_content -Encoding UTF8
    Set-Content "database/migrations/1-create-user.ts" -Value $express_project_database_migrations_user_content -Encoding UTF8
    Set-Content "database/models/index.ts" -Value $express_project_database_models_index_content -Encoding UTF8
    Set-Content "database/models/user.ts" -Value $express_project_database_models_user_content -Encoding UTF8
    Set-Content "database/seeders/user.ts" -Value $express_project_database_seeds_user_content -Encoding UTF8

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
    npm pkg set scripts.db:create="npx sequelize-cli db:create"
    npm pkg set scripts.db:drop="npx sequelize-cli db:drop"
    npm pkg set scripts.db:migrate="npx sequelize-cli db:migrate"
    npm pkg set scripts.db:migrate:fresh="npx sequelize-cli db:migrate:undo"
    npm pkg set scripts.db:migrate:fresh:all="npx sequelize-cli db:migrate:undo:all"
    npm pkg set scripts.db:seed="npx sequelize-cli db:seed:all"
    npm pkg set scripts.db:seed:fresh="npx sequelize-cli db:seed:undo"
    npm pkg set scripts.db:seed:fresh:all="npx sequelize-cli db:seed:undo:all"
    
    Write-Host "Formatting project code..."
    npm run format
    
    $GIT = Read-Host "Would you like to initialize Git? (Y/N)"
    if ($GIT.Trim() -match '^[Yy]') {
        git init
        git add -A
        git commit -m "Initial commit"
    }

    Write-Host "Project setup done! Happy coding"
}
