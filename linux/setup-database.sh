#!/usr/bin/env bash

express_database() {
    if [[ ! -f "package.json" ]]; then
        echo "package.json not found. Please run this command inside a Node.js project."
        exit 1
    fi

    echo "Select the database you want to use:"
    echo "1) MySQL"
    echo "2) MariaDB"
    echo "3) PostgreSQL"
    echo "4) MongoDB"
    echo ""
    read -r -p "Enter your choice (1-4) " db_choice

    db_type="sql"
    case "$db_choice" in
        1)
            db_dialect="mysql"
            echo "Installing Sequelize dependencies..."
            npm install sequelize mysql2
            ;;
        2)
            db_dialect="mariadb"
            echo "Installing Sequelize dependencies..."
            npm install sequelize mariadb
            ;;
        3)
            db_dialect="postgres"
            echo "Installing Sequelize dependencies..."
            npm install sequelize pg pg-hstore
            ;;
        4)
            db_type="mongo"
            echo "Installing Mongoose dependencies..."
            npm install mongoose
            ;;
        *)
            echo "Invalid choice. Using PostgreSQL by default."
            db_dialect="postgres"
            echo "Installing Sequelize dependencies..."
            npm install sequelize pg pg-hstore
            ;;
    esac

    if [[ "$db_type" == "mongo" ]]; then
        echo "Installing Mongoose development dependencies..."
        npm install --save-dev tsx @types/express
    else
        echo "Installing Sequelize development dependencies..."
        npm install --save-dev sequelize-cli tsx @types/express
        echo "Database driver successfully installed for $db_dialect"
    fi

    if [[ "$db_type" == "mongo" ]]; then
        for d in configs database/models; do
            mkdir -p "$d"
        done

        for file in ".env" ".env.example"; do
            [[ -f "$file" ]] || touch "$file"

            grep -q "^MONGO_URI=" "$file" || echo "MONGO_URI=mongodb://localhost:27017/db_name" >> "$file"
            grep -q "^MONGO_DB_NAME=" "$file" || echo "MONGO_DB_NAME=db_name" >> "$file"
            echo "" >> "$file"
        done

        cat > "configs/database.ts" <<'EOF'
import mongoose from 'mongoose';

const MONGO_URI = process.env.MONGO_URI || 'mongodb://localhost:27017/db_name';
const MONGO_DB_NAME = process.env.MONGO_DB_NAME || 'db_name';

export const connectDB = async (): Promise<typeof mongoose> => {
    const connection = await mongoose.connect(MONGO_URI, {
        dbName: MONGO_DB_NAME,
    });
    console.log(`MongoDB connected: ${MONGO_URI}`);
    return connection;
};

export const disconnectDB = async (): Promise<void> => {
    await mongoose.disconnect();
};

export default mongoose;
EOF

        cat > "database/connect.ts" <<'EOF'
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
EOF

        npm pkg set scripts.db:connect="tsx database/connect.ts"

        cat > "README_MONGO.md" <<'EOF'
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
EOF

        echo "Formatting project code..."
        npm run format

        echo "Mongoose setup completed successfully!"
        echo "Configuration files generated and environment variables initialized."
        echo "You can now run: npm run db:connect"
        return
    fi

    for d in configs database/models database/migrations database/seeders; do
        mkdir -p "$d"
    done

    if [[ "$db_dialect" == 'postgres' ]]; then
        db_port=5432
    else
        db_port=3306
    fi

    cat > "configs/sequelize-cli.cjs" <<EOF
        require('dotenv').config();

        module.exports = {
            development: {
                username: process.env.DB_USER,
                password: process.env.DB_PASSWORD,
                database: process.env.DB_NAME,
                host: process.env.DB_HOST,
                port: parseInt(process.env.DB_PORT || '$db_port', 10),
                dialect: '$db_dialect',
            },
            test: {
                username: process.env.DB_USER,
                password: process.env.DB_PASSWORD,
                database: process.env.DB_NAME,
                host: process.env.DB_HOST,
                port: parseInt(process.env.DB_PORT || '$db_port', 10),
                dialect: '$db_dialect',
                logging: false,
            },
            production: {
                username: process.env.DB_USER,
                password: process.env.DB_PASSWORD,
                database: process.env.DB_NAME,
                host: process.env.DB_HOST,
                port: parseInt(process.env.DB_PORT || '$db_port', 10),
                dialect: '$db_dialect',
                logging: false,
            },
        };
EOF

    npm pkg set scripts.db:create="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs db:create"
    npm pkg set scripts.db:drop="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs db:drop"
    npm pkg set scripts.db:migrate="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --migrations-path database/migrations db:migrate"
    npm pkg set scripts.db:migrate:fresh="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --migrations-path database/migrations db:migrate:undo"
    npm pkg set scripts.db:migrate:fresh:all="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --migrations-path database/migrations db:migrate:undo:all"
    npm pkg set scripts.db:seed="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --seeders-path database/seeders db:seed:all"
    npm pkg set scripts.db:seed:fresh="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --seeders-path database/seeders db:seed:undo"
    npm pkg set scripts.db:seed:fresh:all="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --seeders-path database/seeders db:seed:undo:all"

    if [[ "$db_dialect" == 'postgres' ]]; then
        db_port=5432
        db_user='postgres'
    else
        db_port=3306
        db_user='root'
    fi

    for file in ".env" ".env.example"; do
        [[ -f "$file" ]] || touch "$file"

        grep -q "^DB_HOST=" "$file" || echo "DB_HOST=localhost" >> "$file"
        grep -q "^DB_PORT=" "$file" || echo "DB_PORT=$db_port" >> "$file"
        grep -q "^DB_USER=" "$file" || echo "DB_USER=$db_user" >> "$file"
        grep -q "^DB_PASSWORD=" "$file" || echo "DB_PASSWORD=db_password" >> "$file"
        grep -q "^DB_NAME=" "$file" || echo "DB_NAME=db_name" >> "$file"
        grep -q "^DIALECT=" "$file" || echo "DIALECT=$db_dialect" >> "$file"
        echo "" >> "$file"
    done

    echo "Formatting project code..."
    npm run format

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

    echo "Sequelize setup completed successfully!"
    echo "Configuration files generated and environment variables initialized."
    echo "You can now run: npm run db:migrate"
}

setup_express_database() {
    express_database
}
