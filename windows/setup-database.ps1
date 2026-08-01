function express_project_sequelize_cli_content {
    param([Parameter(Mandatory = $true)][string]$DB_DIALECT)

    if ($DB_DIALECT -eq 'postgres') {
        $PORT = 5432
    } else {
        $PORT = 3306
    }

    return @"
        require('dotenv').config();

        module.exports = {
            development: {
                username: process.env.DB_USER,
                password: process.env.DB_PASSWORD,
                database: process.env.DB_NAME,
                host: process.env.DB_HOST,
                port: parseInt(process.env.DB_PORT || '$PORT', 10),
                dialect: '$DB_DIALECT',
            },
            test: {
                username: process.env.DB_USER,
                password: process.env.DB_PASSWORD,
                database: process.env.DB_NAME,
                host: process.env.DB_HOST,
                port: parseInt(process.env.DB_PORT || '$PORT', 10),
                dialect: '$DB_DIALECT',
                logging: false,
            },
            production: {
                username: process.env.DB_USER,
                password: process.env.DB_PASSWORD,
                database: process.env.DB_NAME,
                host: process.env.DB_HOST,
                port: parseInt(process.env.DB_PORT || '$PORT', 10),
                dialect: '$DB_DIALECT',
                logging: false,
            },
        };
"@
}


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


function Express-Database {
    if (-Not (Test-Path "package.json")) {
        Write-Host "package.json not found. Please run this command inside a Node.js project."
        exit 1
    }

    Write-Host "Installing Sequelize dependencies..."
    npm install sequelize

    Write-Host "Installing Sequelize development dependencies..."
    npm install --save-dev sequelize-cli tsx @types/express

    Write-Host "Select the database you want to use:"
    Write-Host "1) MySQL"
    Write-Host "2) MariaDB"
    Write-Host "3) PostgreSQL"

    $DB_CHOICE = Read-Host "Enter your choice (1-3)"

    switch ($DB_CHOICE) {
        "1" {
            $DB_DIALECT = "mysql"
            npm install mysql2
        }
        "2" {
            $DB_DIALECT = "mariadb"
            npm install mariadb
        }
        "3" {
            $DB_DIALECT = "postgres"
            npm install pg pg-hstore
        }
        default {
            Write-Host "Invalid choice. Using PostgreSQL by default."
            $DB_DIALECT = "postgres"
            npm install pg pg-hstore
        }
    }

    Write-Host "Database driver successfully installed for $DB_DIALECT"

    $dirs = @(
        "configs",
        "database/models",
        "database/migrations",
        "database/seeders"
    )
    foreach ($d in $dirs) { if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null } }

    $sequelize_cli_content = express_project_sequelize_cli_content $DB_DIALECT
    Set-Content "configs/sequelize-cli.cjs" -Value $sequelize_cli_content -Encoding UTF8

    npm pkg set scripts.db:create="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs db:create"
    npm pkg set scripts.db:drop="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs db:drop"
    npm pkg set scripts.db:migrate="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --migrations-path database/migrations db:migrate"
    npm pkg set scripts.db:migrate:fresh="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --migrations-path database/migrations db:migrate:undo"
    npm pkg set scripts.db:migrate:fresh:all="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --migrations-path database/migrations db:migrate:undo:all"
    npm pkg set scripts.db:seed="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --seeders-path database/seeders db:seed:all"
    npm pkg set scripts.db:seed:fresh="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --seeders-path database/seeders db:seed:undo"
    npm pkg set scripts.db:seed:fresh:all="tsx node_modules/sequelize-cli/lib/sequelize --config configs/sequelize-cli.cjs --seeders-path database/seeders db:seed:undo:all"

    if ($DB_DIALECT -eq 'postgres') {
        $PORT = 5432
        $USER = 'postgres'
    } else {
        $PORT = 3306
        $USER = 'root'
    }

    $files = @(".env", ".env.example")
    $db_vars = @{
        "DB_HOST" = "localhost"
        "DB_PORT" = "$PORT"
        "DB_USER" = $USER
        "DB_PASSWORD" = "db_password"
        "DB_NAME" = "db_name"
        "DIALECT" = $DB_DIALECT
    }

    foreach ($file in $files) {
        if (-Not (Test-Path $file)) {
            New-Item -ItemType File -Path $file | Out-Null
        }

        $content = Get-Content $file -Raw

        foreach ($key in $db_vars.Keys) {
            # Use multiline regex to check if the key already exists in the file
            if ($content -notmatch "(?m)^$key=") {
                Add-Content -Path $file -Value "$key=$($db_vars[$key])"
            }
        }
        Add-Content -Path $file -Value "`n"
    }

    Write-Host "Formatting project code..."
    npm run format

    Set-Content "README_SEQUELIZE.md" -Value $express_project_readme_sequelize_content -Encoding UTF8

    Write-Host "Sequelize setup completed successfully!"
    Write-Host "Configuration files generated and environment variables initialized."
    Write-Host "You can now run: npm run db:migrate"
}


function Setup-Express-Database {
    Express-Database
}
