#!/usr/bin/env bash

express_auth() {
    if [[ ! -f "package.json" ]]; then
        echo "package.json not found. Run this inside a Node.js project."
        exit 1
    fi

    if [[ ! -f "app/services/response.service.ts" ]]; then
        echo "response.service.ts not found. Run create_express first to generate the base project."
        exit 1
    fi

    echo "Installing authentication dependencies..."
    npm install bcrypt jsonwebtoken
    npm install -D @types/jsonwebtoken @types/bcrypt @types/express

    for d in app/services app/middlewares; do
        mkdir -p "$d"
    done

    cat > "app/services/auth.service.ts" <<'EOF'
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
EOF

    cat > "app/middlewares/auth.middleware.ts" <<'EOF'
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
EOF

    for file in ".env" ".env.example"; do
        [[ -f "$file" ]] || touch "$file"

        grep -q "^CLIENT_SECRET=" "$file" || echo "CLIENT_SECRET=client-secret" >> "$file"
        echo "" >> "$file"
    done

    echo "Formatting project code..."
    npm run format

    echo "Authentication setup completed successfully!"
    echo "JWT service and auth middleware are ready to use."
    echo "Protect your routes using authMiddleware."
}

setup_express_auth() {
    express_auth
}
