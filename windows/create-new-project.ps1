$express_project_tsconfig_content = @'
{
    "compilerOptions": {
        "rootDir": ".",
        "outDir": "./dist",

        "module": "NodeNext",
        "moduleResolution": "NodeNext",
        "target": "ESNext",
        "lib": ["ESNext"],

        "types": ["node", "jest"],

        "strict": true,
        "noUnusedLocals": true,
        "noUnusedParameters": true,
        "noFallthroughCasesInSwitch": true,

        "esModuleInterop": true,
        "skipLibCheck": true,

        "noUncheckedIndexedAccess": true,
        "verbatimModuleSyntax": true,
        "isolatedModules": true,
        "forceConsistentCasingInFileNames": true,

        "sourceMap": true
    },
    "include": [
        "main.ts",
        "app.ts",
        "app/**/*.ts",
        "configs/**/*.ts",
        "database/**/*.ts",
        "tests/**/*.ts"
    ]
}
'@

$express_project_app_content = @'
import express from 'express';
import type { Application, Request, Response, NextFunction } from 'express';
import swaggerUi from 'swagger-ui-express';
import YAML from 'yamljs';
import path from 'path';
import fs from 'fs';
import cors from 'cors';
import session from 'express-session';
import cookieParser from 'cookie-parser';
import basicAuth from 'express-basic-auth';
import routes from './app/routes/index.js';
import { config } from './configs/env.js';
import { error } from './app/services/response.service.js';

const app: Application = express();

const docsDir = path.join(process.cwd(), 'docs');
const swaggerDocument: Record<string, unknown> = {};

if (fs.existsSync(docsDir)) {
    const files = fs
        .readdirSync(docsDir)
        .filter((file) => file.endsWith('.yaml') || file.endsWith('.yml'));

    const yamlContents = files.map(
        (file) => YAML.load(path.join(docsDir, file)) as Record<string, unknown>,
    );

    Object.assign(swaggerDocument, ...yamlContents);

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
    basicAuth({
        users: { [config.swaggerUser]: config.swaggerPassword },
        challenge: true,
        realm: 'Swagger Docs',
    }),
    swaggerUi.serve,
    swaggerUi.setup(swaggerDocument),
);

app.get('/', (_req: Request, res: Response) => {
    res.send({ message: 'Bienvenue sur mon API en TypeScript !' });
});

app.use('/api', routes);

app.use((_req: Request, res: Response) => {
    error(res, 'Route not found', 404, { code: 'NOT_FOUND' });
});

app.use((err: Error, _req: Request, res: Response, _next: NextFunction) => {
    console.error('Unhandled error:', err);
    error(res, 'Internal server error', 500, { code: 'INTERNAL_ERROR' });
});

export default app;
'@

$express_project_main_content = @'
import app from './app.js';
import { config } from './configs/env.js';

app.listen(config.port, () => {
    console.log(`Serveur : http://localhost:${config.port}`);
    console.log(`Documentation : http://localhost:${config.port}/api-docs`);
});
'@

$express_project_jest_config_content = @'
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

$express_project_prettierignore_content = @'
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

$express_project_gitignore_content = @'
node_modules
dist
coverage
.env
*.log
.DS_Store
private
uploads
'@

$express_project_sequelize_cli_cjs_content = @'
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
'@

$express_project_readme_sequelize_content = @'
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
'@

$express_project_tests_index_content = @'
import app from '../app.js';

export default app;
'@

$express_project_tests_example_content = @'
import request from 'supertest';
import app from './index.js';
import { sequelize } from '../database/models/index.js';

describe('User API Tests', () => {
    afterAll(async () => {
        await sequelize.close();
    });

    describe('GET /', () => {
        it('doit retourner le message de bienvenue (200)', async () => {
            const response = await request(app).get('/');

            expect(response.statusCode).toBe(200);
            expect(response.body.message).toBeDefined();
        });
    });

    describe('GET /api/v1/users', () => {
        it('doit retourner la liste des utilisateurs (200)', async () => {
            const response = await request(app).get('/api/v1/users');

            expect(response.statusCode).toBe(200);
            expect(response.body.success).toBe(true);
            expect(Array.isArray(response.body.data)).toBe(true);

            if (response.body.data.length > 0) {
                expect(response.body.data[0]).toHaveProperty('id');
                expect(response.body.data[0]).toHaveProperty('name');
                expect(response.body.data[0]).toHaveProperty('email');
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
            expect(response.body.success).toBe(true);
            expect(response.body.data).toHaveProperty('id');
            expect(response.body.data.name).toBe(newUser.name);
            expect(response.body.data.email).toBe(newUser.email);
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
            expect(response.body.success).toBe(false);
            expect(response.body.message).toBeDefined();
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

    describe('Routes inconnues', () => {
        it('doit retourner 404 sur une route inexistante', async () => {
            const response = await request(app).get('/api/v1/unknown');

            expect(response.statusCode).toBe(404);
            expect(response.body.success).toBe(false);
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
            defaultValue: DataTypes.NOW,
        },
        updatedAt: {
            allowNull: false,
            type: DataTypes.DATE,
            defaultValue: DataTypes.NOW,
        },
    });
}

export async function down(queryInterface: QueryInterface) {
    await queryInterface.dropTable('Users');
}

export default { up, down };
'@

$express_project_database_models_index_content = @'
import { Sequelize, DataTypes } from 'sequelize';
import databaseConfig from '../../configs/database.js';
import { config as envConfig } from '../../configs/env.js';
import defineUser from './user.js';

const env = envConfig.nodeEnv;
const config = databaseConfig[env];

const sequelize = new Sequelize(config);

const User = defineUser(sequelize, DataTypes);

const db = { User, sequelize, Sequelize };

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
            createdAt: {
                type: dataTypes.DATE,
                allowNull: false,
            },
            updatedAt: {
                type: dataTypes.DATE,
                allowNull: false,
            },
        },
        {
            sequelize,
            modelName: 'User',
            tableName: 'Users',
            timestamps: true,
        },
    );

    return User;
};
'@

$express_project_database_seeds_user_content = @'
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
'@

$express_project_configs_database_content = @'
import { config as env } from './env.js';
import type { Dialect, Options } from 'sequelize';

type Environment = 'development' | 'test' | 'production';

const databaseConfig: Record<Environment, Options> = {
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
'@

$express_project_configs_env_content = @'
import dotenv from 'dotenv';

dotenv.config();

type NodeEnv = 'development' | 'test' | 'production';
type DialectName = 'mysql' | 'postgres' | 'sqlite' | 'mariadb' | 'mssql';

interface DatabaseEnv {
    name: string;
    user: string;
    password: string;
    host: string;
    port: number;
    dialect: DialectName;
}

interface EnvConfig {
    port: number;
    nodeEnv: NodeEnv;
    sessionSecret: string;
    swaggerUser: string;
    swaggerPassword: string;
    db: DatabaseEnv;
}

const parsePort = (value: string | undefined, fallback: number): number => {
    const parsed = Number(value);
    return Number.isInteger(parsed) && parsed > 0 ? parsed : fallback;
};

export const config: EnvConfig = {
    port: parsePort(process.env.PORT, 3000),
    nodeEnv: (process.env.NODE_ENV as NodeEnv) || 'development',
    sessionSecret: process.env.SESSION_SECRET || 'session-secret-key',
    swaggerUser: process.env.SWAGGER_USER || 'admin',
    swaggerPassword: process.env.SWAGGER_PASSWORD || 'admin@2026',
    db: {
        name: process.env.DB_NAME || 'postgres',
        user: process.env.DB_USER || 'postgres',
        password: process.env.DB_PASSWORD || '',
        host: process.env.DB_HOST || 'localhost',
        port: parsePort(process.env.DB_PORT, 5432),
        dialect: (process.env.DIALECT as DialectName) || 'postgres',
    },
};
'@

$express_project_app_services_response_content = @'
import type { Response } from 'express';

export interface SuccessResponse<T> {
    success: true;
    message: string;
    data: T;
}

export interface ErrorResponse {
    success: false;
    message: string;
    details?: unknown;
}

export const success = <T>(
    res: Response,
    data: T,
    message = 'Success',
    statusCode = 200,
): Response =>
    res.status(statusCode).json({
        success: true,
        message,
        data,
    });

export const error = (
    res: Response,
    message: string,
    statusCode = 500,
    details?: unknown,
): Response =>
    res.status(statusCode).json({
        success: false,
        message,
        ...(details !== undefined ? { details } : {}),
    });
'@

$express_project_app_controllers_user_controller_content = @'
import type { Request, Response } from 'express';
import UserRepository from '../repositories/UserRepository.js';
import { success, error } from '../services/response.service.js';

export class UserController {
    public async getAllUsers(_req: Request, res: Response): Promise<Response> {
        try {
            const users = await UserRepository.findAll();
            return success(res, users, 'Users retrieved successfully');
        } catch (err) {
            const message = err instanceof Error ? err.message : 'Unknown error';
            console.error('Error GET Users:', message);
            return error(res, 'Server error', 500, { code: 'FETCH_USERS_FAILED' });
        }
    }

    public async createUser(req: Request, res: Response): Promise<Response> {
        try {
            const newUser = await UserRepository.create(req.body);
            return success(res, newUser, 'User created successfully', 201);
        } catch (err) {
            const message = err instanceof Error ? err.message : 'Unknown error';
            return error(res, message, 400, { code: 'CREATE_USER_FAILED' });
        }
    }
}

export const userController = new UserController();
'@

$express_project_app_repositories_base_repository_content = @'
import { Model, type ModelStatic } from 'sequelize';
import type {
    Attributes,
    CreationAttributes,
    WhereOptions,
} from 'sequelize';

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

    async findByWhere(where: WhereOptions<T>): Promise<T | null> {
        return await this.model.findOne({ where });
    }

    async create(data: CreationAttributes<T>): Promise<T> {
        return await this.model.create(data);
    }

    async update(id: number, data: Partial<Attributes<T>>): Promise<[number]> {
        return await this.model.update(data, {
            where: { id } as unknown as WhereOptions<T>,
        });
    }

    async delete(id: number): Promise<number> {
        return await this.model.destroy({
            where: { id } as unknown as WhereOptions<T>,
        });
    }
}
'@

$express_project_app_repository_user_repository_content = @'
import { BaseRepository } from './BaseRepository.js';
import db from '../../database/models/index.js';

type UserInstance = InstanceType<typeof db.User>;

export class UserRepository extends BaseRepository<UserInstance> {
    constructor() {
        super(db.User);
    }

    async findByEmail(email: string): Promise<UserInstance | null> {
        return await this.findByWhere({ email });
    }
}

export default new UserRepository();
'@

$express_project_app_routes_v1_user_content = @'
import { Router } from 'express';
import { userController } from '../../controllers/user.controller.js';

const router = Router();

router.get('/users', userController.getAllUsers);
router.post('/users', userController.createUser);

export default router;
'@

$express_project_app_routes_index_content = @'
import { Router } from 'express';
import v1Routes from './v1/user.js';

const router = Router();

router.use('/v1', v1Routes);

export default router;
'@

$express_project_env_example_mongo_content = @'
PORT=3000
NODE_ENV=development

SESSION_SECRET=session-secret-key
SWAGGER_USER=swagger_user
SWAGGER_PASSWORD=swagger_password

MONGO_URI=mongodb://localhost:27017/database_name
MONGO_DB_NAME=database_name
'@

$express_project_mongo_env_content = @'
import dotenv from 'dotenv';

dotenv.config();

type NodeEnv = 'development' | 'test' | 'production';

interface EnvConfig {
    port: number;
    nodeEnv: NodeEnv;
    sessionSecret: string;
    swaggerUser: string;
    swaggerPassword: string;
    mongoUri: string;
    mongoDbName: string;
}

const parsePort = (value: string | undefined, fallback: number): number => {
    const parsed = Number(value);
    return Number.isInteger(parsed) && parsed > 0 ? parsed : fallback;
};

export const config: EnvConfig = {
    port: parsePort(process.env.PORT, 3000),
    nodeEnv: (process.env.NODE_ENV as NodeEnv) || 'development',
    sessionSecret: process.env.SESSION_SECRET || 'session-secret-key',
    swaggerUser: process.env.SWAGGER_USER || 'admin',
    swaggerPassword: process.env.SWAGGER_PASSWORD || 'admin@2026',
    mongoUri: process.env.MONGO_URI || 'mongodb://localhost:27017/database_name',
    mongoDbName: process.env.MONGO_DB_NAME || 'database_name',
};
'@

$express_project_mongo_database_content = @'
import mongoose from 'mongoose';
import { config as env } from './env.js';

export const connectDB = async (): Promise<typeof mongoose> => {
    const connection = await mongoose.connect(env.mongoUri, {
        dbName: env.mongoDbName,
    });
    console.log(`MongoDB connected: ${env.mongoUri}`);
    return connection;
};

export const disconnectDB = async (): Promise<void> => {
    await mongoose.disconnect();
};

export default mongoose;
'@

$express_project_mongo_connect_content = @'
import { connectDB, disconnectDB } from '../configs/database.js';

const check = async (): Promise<void> => {
    try {
        await connectDB();
        console.log('MongoDB connection OK');
    } finally {
        await disconnectDB();
    }
};

void check();
'@

$express_project_mongo_models_index_content = @'
import mongoose from 'mongoose';
import UserModel from './user.js';

export const db = {
    User: UserModel,
    mongoose,
};

export { mongoose };
export default db;
'@

$express_project_mongo_models_user_content = @'
import { Schema, model, type InferSchemaType } from 'mongoose';

const userSchema = new Schema(
    {
        name: {
            type: String,
            required: true,
            trim: true,
        },
        email: {
            type: String,
            required: true,
            unique: true,
            lowercase: true,
            trim: true,
            match: /^[^\s@]+@[^\s@]+\.[^\s@]+$/,
        },
    },
    {
        timestamps: true,
    },
);

export type User = InferSchemaType<typeof userSchema>;

export const UserModel = model('User', userSchema);

export default UserModel;
'@

$express_project_mongo_base_repository_content = @'
import type { Model, FilterQuery, UpdateQuery } from 'mongoose';

export abstract class BaseRepository<T> {
    protected model: Model<T>;

    constructor(model: Model<T>) {
        this.model = model;
    }

    async findAll() {
        return await this.model.find();
    }

    async findById(id: string) {
        return await this.model.findById(id);
    }

    async findByWhere(where: FilterQuery<T>) {
        return await this.model.findOne(where);
    }

    async create(data: Partial<T>) {
        return await this.model.create(data);
    }

    async update(id: string, data: UpdateQuery<T>) {
        return await this.model.findByIdAndUpdate(id, data, { new: true });
    }

    async delete(id: string) {
        return await this.model.findByIdAndDelete(id);
    }
}
'@

$express_project_mongo_user_repository_content = @'
import { BaseRepository } from './BaseRepository.js';
import UserModel, { type User } from '../../database/models/user.js';

export class UserRepository extends BaseRepository<User> {
    constructor() {
        super(UserModel);
    }

    async findByEmail(email: string) {
        return await this.findByWhere({ email });
    }
}

export default new UserRepository();
'@

$express_project_mongo_tests_content = @'
import request from 'supertest';
import app from './index.js';
import { connectDB, disconnectDB } from '../configs/database.js';
import UserModel from '../database/models/user.js';

describe('User API Tests', () => {
    beforeAll(async () => {
        await connectDB();
        await UserModel.deleteMany({});
    });

    afterAll(async () => {
        await UserModel.deleteMany({});
        await disconnectDB();
    });

    describe('GET /', () => {
        it('doit retourner le message de bienvenue (200)', async () => {
            const response = await request(app).get('/');

            expect(response.statusCode).toBe(200);
            expect(response.body.message).toBeDefined();
        });
    });

    describe('GET /api/v1/users', () => {
        it('doit retourner la liste des utilisateurs (200)', async () => {
            const response = await request(app).get('/api/v1/users');

            expect(response.statusCode).toBe(200);
            expect(response.body.success).toBe(true);
            expect(Array.isArray(response.body.data)).toBe(true);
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
            expect(response.body.success).toBe(true);
            expect(response.body.data).toHaveProperty('_id');
            expect(response.body.data).toHaveProperty('name');
            expect(response.body.data).toHaveProperty('email');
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
            expect(response.body.success).toBe(false);
            expect(response.body.message).toBeDefined();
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

    describe('Routes inconnues', () => {
        it('doit retourner 404 sur une route inexistante', async () => {
            const response = await request(app).get('/api/v1/unknown');

            expect(response.statusCode).toBe(404);
            expect(response.body.success).toBe(false);
        });
    });
});
'@

$express_project_mongo_docs_content = @'
openapi: 3.0.0
info:
    title: Mon API Express TypeScript
    version: 1.0.0
    description: Documentation de mon API avec Swagger et YAML (MongoDB + Mongoose)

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
                _id:
                    type: string
                    format: objectId
                    example: 665c3a1f2e6f9a3b4c5d6e7f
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

$express_project_mongo_readme_content = @'
# MongoDB Commands

This project uses MongoDB with Mongoose (TypeScript). Here is the list of useful commands.

---

## Database

### Check the connection:

```bash
npm run db:connect
```

## Connection

The connection is handled by `configs/database.ts` (`connectDB` / `disconnectDB`). The variables `MONGO_URI` and `MONGO_DB_NAME` are read from `.env`.

## Models

Mongoose schemas live in `database/models/`. Each file exports a typed model:

```ts
import UserModel, { type User } from './user.js';

const users = await UserModel.find();
const user = await UserModel.create({ name: 'Alice', email: 'alice@example.com' });
```

## Repositories

Use the base repository to keep the controllers decoupled from Mongoose:

```ts
import UserRepository from '../repositories/UserRepository.js';

const users = await UserRepository.findAll();
const user = await UserRepository.findByEmail('alice@example.com');
```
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
    npm init -y

    Write-Host "`n--- Database Selection ---" -ForegroundColor Cyan
    Write-Host "1. MySQL / MariaDB"
    Write-Host "2. PostgreSQL"
    Write-Host "3. MongoDB"

    $DB_CHOICE = Read-Host "`nEnter your choice [1-3]"

    $db_type = "sql"
    switch ($DB_CHOICE) {
        "1" {
            Write-Host "Installing dependencies (Production)"
            npm install dotenv express swagger-ui-express yamljs cors express-session cookie-parser express-basic-auth sequelize mysql2
            Set-Content ".env" -Value $express_project_env_example_mysql_content -Encoding UTF8
            Set-Content ".env.example" -Value $express_project_env_example_mysql_content -Encoding UTF8
        }
        "2" {
            Write-Host "Installing dependencies (Production)"
            npm install dotenv express swagger-ui-express yamljs cors express-session cookie-parser express-basic-auth sequelize pg pg-hstore
            Set-Content ".env" -Value $express_project_env_example_postgres_content -Encoding UTF8
            Set-Content ".env.example" -Value $express_project_env_example_postgres_content -Encoding UTF8
        }
        "3" {
            Write-Host "Installing dependencies (Production)"
            npm install dotenv express swagger-ui-express yamljs cors express-session cookie-parser express-basic-auth mongoose
            Set-Content ".env" -Value $express_project_env_example_mongo_content -Encoding UTF8
            Set-Content ".env.example" -Value $express_project_env_example_mongo_content -Encoding UTF8
            $db_type = "mongo"
        }
        default {
            Write-Host "Invalid choice. Using PostgreSQL by default."
            npm install dotenv express swagger-ui-express yamljs cors express-session cookie-parser express-basic-auth sequelize pg pg-hstore
            Set-Content ".env" -Value $express_project_env_example_postgres_content -Encoding UTF8
            Set-Content ".env.example" -Value $express_project_env_example_postgres_content -Encoding UTF8
        }
    }

    Write-Host "Installing dependencies (Development)"
    if ($db_type -eq "mongo") {
        npm install -D @types/express @types/jest @types/node @types/supertest @types/swagger-ui-express @types/yamljs @types/cors @types/express-session @types/cookie-parser @types/validator copyfiles jest prettier rimraf supertest ts-jest tsx typescript@^5.9.3
    } else {
        npm install -D @types/express @types/jest @types/node @types/supertest @types/swagger-ui-express @types/yamljs @types/cors @types/express-session @types/cookie-parser @types/validator copyfiles jest prettier rimraf supertest ts-jest tsx typescript@^5.9.3 sequelize-cli
    }

    $dirs = @(
        "app/controllers",
        "app/repositories",
        "app/routes/v1",
        "app/services",
        "configs",
        "database/models",
        "tests",
        "docs"
    )
    if ($db_type -ne "mongo") {
        $dirs += @("database/migrations", "database/seeders")
    }
    foreach ($d in $dirs) { if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null } }

    Set-Content "tsconfig.json" -Value $express_project_tsconfig_content -Encoding UTF8
    Set-Content "app.ts" -Value $express_project_app_content -Encoding UTF8
    Set-Content "main.ts" -Value $express_project_main_content -Encoding UTF8
    Set-Content "jest.config.cjs" -Value $express_project_jest_config_content -Encoding UTF8
    Set-Content ".gitignore" -Value $express_project_gitignore_content -Encoding UTF8
    Set-Content ".prettierrc" -Value $express_project_prettierrc_content -Encoding UTF8
    Set-Content ".prettierignore" -Value $express_project_prettierignore_content -Encoding UTF8
    Set-Content "tests/index.ts" -Value $express_project_tests_index_content -Encoding UTF8
    Set-Content "tests/user.test.ts" -Value $express_project_tests_example_content -Encoding UTF8
    Set-Content "docs/main.yaml" -Value $express_project_docs_main_yaml_content -Encoding UTF8
    Set-Content "configs/env.ts" -Value $express_project_configs_env_content -Encoding UTF8
    Set-Content "configs/database.ts" -Value $express_project_configs_database_content -Encoding UTF8
    Set-Content "app/services/response.service.ts" -Value $express_project_app_services_response_content -Encoding UTF8
    Set-Content "app/controllers/user.controller.ts" -Value $express_project_app_controllers_user_controller_content -Encoding UTF8
    Set-Content "app/repositories/BaseRepository.ts" -Value $express_project_app_repositories_base_repository_content -Encoding UTF8
    Set-Content "app/repositories/UserRepository.ts" -Value $express_project_app_repository_user_repository_content -Encoding UTF8
    Set-Content "app/routes/v1/user.ts" -Value $express_project_app_routes_v1_user_content -Encoding UTF8
    Set-Content "app/routes/index.ts" -Value $express_project_app_routes_index_content -Encoding UTF8

    Set-Content "configs/sequelize-cli.cjs" -Value $express_project_sequelize_cli_cjs_content -Encoding UTF8
    Set-Content "database/migrations/1-create-user.ts" -Value $express_project_database_migrations_user_content -Encoding UTF8
    Set-Content "database/models/index.ts" -Value $express_project_database_models_index_content -Encoding UTF8
    Set-Content "database/models/user.ts" -Value $express_project_database_models_user_content -Encoding UTF8
    Set-Content "database/seeders/user.ts" -Value $express_project_database_seeds_user_content -Encoding UTF8

    if ($db_type -eq "mongo") {
        Remove-Item "configs/sequelize-cli.cjs" -ErrorAction SilentlyContinue
        Remove-Item "database/migrations" -Recurse -Force -ErrorAction SilentlyContinue
        Remove-Item "database/seeders" -Recurse -Force -ErrorAction SilentlyContinue
        Set-Content "configs/env.ts" -Value $express_project_mongo_env_content -Encoding UTF8
        Set-Content "configs/database.ts" -Value $express_project_mongo_database_content -Encoding UTF8
        Set-Content "database/connect.ts" -Value $express_project_mongo_connect_content -Encoding UTF8
        Set-Content "database/models/index.ts" -Value $express_project_mongo_models_index_content -Encoding UTF8
        Set-Content "database/models/user.ts" -Value $express_project_mongo_models_user_content -Encoding UTF8
        Set-Content "app/repositories/BaseRepository.ts" -Value $express_project_mongo_base_repository_content -Encoding UTF8
        Set-Content "app/repositories/UserRepository.ts" -Value $express_project_mongo_user_repository_content -Encoding UTF8
        Set-Content "tests/user.test.ts" -Value $express_project_mongo_tests_content -Encoding UTF8
        Set-Content "docs/main.yaml" -Value $express_project_mongo_docs_content -Encoding UTF8
    }

    npm pkg set main="main.ts"
    npm pkg set type="module"
    npm pkg set scripts.dev="tsx watch main.ts"
    npm pkg set scripts.typecheck="tsc --noEmit"
    npm pkg set scripts.clean="rimraf dist"
    npm pkg set scripts.build="npm run clean && npx tsc && npx copyfiles -u 0 docs/*.yaml dist/"
    npm pkg set scripts.start="node dist/main.js"
    npm pkg set scripts.format="prettier --write ."
    npm pkg set scripts.check-format="prettier --check ."
    npm pkg set scripts.test="node --experimental-vm-modules node_modules/jest/bin/jest.js --forceExit"
    npm pkg set scripts.test:watch="npm test -- --watchAll"
    npm pkg set scripts.test:cov="npm test -- --coverage"
    if ($db_type -eq "mongo") {
        npm pkg set scripts.db:connect="tsx database/connect.ts"
    } else {
        npm pkg set scripts.db:create="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs db:create"
        npm pkg set scripts.db:drop="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs db:drop"
        npm pkg set scripts.db:migrate="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --migrations-path database/migrations db:migrate"
        npm pkg set scripts.db:migrate:fresh="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --migrations-path database/migrations db:migrate:undo"
        npm pkg set scripts.db:migrate:fresh:all="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --migrations-path database/migrations db:migrate:undo:all"
        npm pkg set scripts.db:seed="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --seeders-path database/seeders db:seed:all"
        npm pkg set scripts.db:seed:fresh="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --seeders-path database/seeders db:seed:undo"
        npm pkg set scripts.db:seed:fresh:all="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --seeders-path database/seeders db:seed:undo:all"
    }
    Set-Content "README_SEQUELIZE.md" -Value $express_project_readme_sequelize_content -Encoding UTF8
    if ($db_type -eq "mongo") {
        Remove-Item "README_SEQUELIZE.md" -ErrorAction SilentlyContinue
        Set-Content "README_MONGO.md" -Value $express_project_mongo_readme_content -Encoding UTF8
    }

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

function New-Express-Project {
    New-Express @args
}

function Create-Express {
    New-Express @args
}

function Create-Express-Project {
    New-Express @args
}
