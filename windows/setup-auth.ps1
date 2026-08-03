$express_project_auth_service_content = @'
import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';

export interface TokenPair {
    accessToken: string;
    refreshToken: string;
}

export class PasswordService {
    static SALT_ROUNDS = 10;

    static async hashPassword(password: string): Promise<string> {
        return bcrypt.hash(password, PasswordService.SALT_ROUNDS);
    }

    static async comparePassword(password: string, hash: string): Promise<boolean> {
        return bcrypt.compare(password, hash);
    }
}

export class JwtService {
    static get CLIENT_SECRET(): string {
        return process.env.CLIENT_SECRET || 'client-secret';
    }
    static ACCESS_TOKEN_EXPIRATION = '15m' as const;
    static ONE_DAY = 60 * 60 * 24;
    static SEVEN_DAYS = JwtService.ONE_DAY * 7;

    static generateTokens(
        userId: number | string,
        email: string,
        rememberMe = false,
    ): TokenPair {
        const refreshExpiration = rememberMe ? JwtService.SEVEN_DAYS : JwtService.ONE_DAY;

        const accessToken = jwt.sign(
            { id: userId, email },
            JwtService.CLIENT_SECRET,
            { expiresIn: JwtService.ACCESS_TOKEN_EXPIRATION },
        );

        const refreshToken = jwt.sign(
            { id: userId },
            JwtService.CLIENT_SECRET,
            { expiresIn: refreshExpiration },
        );

        return { accessToken, refreshToken };
    }
}
'@

$express_project_auth_middleware_content = @'
import jwt from 'jsonwebtoken';
import type { JwtPayload } from 'jsonwebtoken';
import type { Request, Response, NextFunction } from 'express';
import { error } from '../services/response.service.js';
import { JwtService } from '../services/auth.service.js';

export interface AuthRequest extends Request {
    user?: JwtPayload;
}

export const authMiddleware = (
    req: AuthRequest,
    res: Response,
    next: NextFunction,
): Response | void => {
    const authHeader = req.headers.authorization;

    if (!authHeader) {
        return error(res, 'Authorization header is missing', 401, { code: 'AUTH_HEADER_MISSING' });
    }

    const [scheme, token, ...extra] = authHeader.split(' ');

    if (scheme !== 'Bearer' || !token || extra.length > 0) {
        return error(res, 'Invalid authorization format', 401, { code: 'INVALID_AUTH_FORMAT' });
    }

    try {
        const decoded = jwt.verify(token, JwtService.CLIENT_SECRET) as JwtPayload;

        if (!decoded || !decoded.id) {
            return error(res, 'Invalid token payload', 403, { code: 'INVALID_TOKEN_PAYLOAD' });
        }

        req.user = decoded;
        next();
    } catch (err) {
        if (err instanceof jwt.TokenExpiredError) {
            return error(res, 'Token has expired', 401, { code: 'TOKEN_EXPIRED' });
        }
        if (err instanceof jwt.JsonWebTokenError) {
            return error(res, 'Invalid token', 401, { code: 'INVALID_TOKEN' });
        }
        console.error('Auth error:', err);
        return error(res, 'Authentication failed', 403, { code: 'AUTH_FAILED' });
    }
};
'@

function Express-Auth {
    if (-Not (Test-Path "package.json")) {
        Write-Host "package.json not found. Run this inside a Node.js project."
        exit 1
    }

    if (-Not (Test-Path "app/services/response.service.ts")) {
        Write-Host "response.service.ts not found. Run New-Express first to generate the base project."
        exit 1
    }

    Write-Host "Installing authentication dependencies..."
    npm install bcrypt jsonwebtoken
    npm install -D @types/jsonwebtoken @types/bcrypt @types/express

    $dirs = @(
        "app/services",
        "app/middlewares"
    )
    foreach ($d in $dirs) { if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null } }

    Set-Content "app/services/auth.service.ts" -Value $express_project_auth_service_content -Encoding UTF8
    Set-Content "app/middlewares/auth.middleware.ts" -Value $express_project_auth_middleware_content -Encoding UTF8

    $files = @(".env", ".env.example")

    $auth_vars = @{
        "CLIENT_SECRET" = "client-secret"
    }

    foreach ($file in $files) {
        if (-Not (Test-Path $file)) {
            New-Item -ItemType File -Path $file | Out-Null
        }

        $content = Get-Content $file -Raw

        foreach ($key in $auth_vars.Keys) {
            if ($content -notmatch "(?m)^$key=") {
                Add-Content -Path $file -Value "`n$key=$($auth_vars[$key])"
            }
        }
        Add-Content -Path $file -Value "`n"
    }

    Write-Host "Formatting project code..."
    npm run format

    Write-Host "Authentication setup completed successfully!"
    Write-Host "JWT service and auth middleware are ready to use."
    Write-Host "Protect your routes using authMiddleware."
}

function Setup-Express-Auth {
    Express-Auth
}
