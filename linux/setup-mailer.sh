#!/usr/bin/env bash

express_mailer() {
    if [[ ! -f "package.json" ]]; then
        echo "package.json not found. Run this inside a Node.js project."
        exit 1
    fi

    if [[ ! -f "app/services/response.service.ts" ]]; then
        echo "response.service.ts not found. Run create_express first to generate the base project."
        exit 1
    fi

    echo "Installing email dependencies..."
    npm install nodemailer ejs
    npm install -D @types/nodemailer @types/ejs @types/express

    for d in app/services app/controllers app/routes/groups app/templates; do
        mkdir -p "$d"
    done

    cat > "app/services/email.service.ts" <<'EOF'
import nodemailer, { type Transporter, type SentMessageInfo } from 'nodemailer';
import ejs from 'ejs';
import path from 'path';

interface EmailTemplateOptions {
    to: string;
    subject: string;
    template: string;
    variables?: Record<string, unknown>;
}

export class EmailService {
    static createTransporter(): Transporter {
        return nodemailer.createTransport({
            host: process.env.SMTP_HOST,
            port: Number(process.env.SMTP_PORT) || 587,
            secure: process.env.SMTP_SECURE === 'true',
            auth: {
                user: process.env.SMTP_USER,
                pass: process.env.SMTP_PASS,
            },
        });
    }

    static async sendEmailTemplate({
        to,
        subject,
        template,
        variables = {},
    }: EmailTemplateOptions): Promise<SentMessageInfo> {
        const transporter = EmailService.createTransporter();

        const templatePath = path.join(
            process.cwd(),
            'app',
            'templates',
            `${template}.ejs`,
        );

        const html = await ejs.renderFile(templatePath, {
            ...variables,
            subject,
        });

        const mailOptions = {
            from: process.env.SMTP_FROM || process.env.SMTP_USER,
            to,
            subject,
            html,
        };

        try {
            const info = await transporter.sendMail(mailOptions);
            console.log('Email sent:', info.messageId);
            return info;
        } catch (err) {
            console.error('Email sending error:', err);
            throw err;
        }
    }
}
EOF

    cat > "app/templates/example.ejs" <<'EOF'
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8" />
        <title><%= subject %></title>
        <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    </head>
    <body style="margin:0; padding:0; background-color:#f4f6f8; font-family: Arial, Helvetica, sans-serif;">
        <p style="margin:0 0 16px 0; font-size:16px;">
            Hello <strong><%= name %></strong>,
        </p>
    </body>
</html>
EOF

    cat > "app/controllers/email.controller.ts" <<'EOF'
import type { Request, Response } from 'express';
import { EmailService } from '../services/email.service.js';
import { success, error } from '../services/response.service.js';

export const sendTestEmail = async (
    req: Request,
    res: Response,
): Promise<Response> => {
    const { to, name } = req.body as { to?: string; name?: string };

    if (!to) {
        return error(res, 'Recipient email (to) is required', 400);
    }

    try {
        await EmailService.sendEmailTemplate({
            to,
            subject: 'Test Email',
            template: 'example',
            variables: {
                name: name || 'User',
            },
        });

        return success(res, null, 'Email sent successfully');
    } catch (err) {
        console.error('EmailController error:', err);
        return error(res, 'Failed to send email');
    }
};
EOF

    cat > "app/routes/groups/email.ts" <<'EOF'
import { Router } from 'express';
import { sendTestEmail } from '../../controllers/email.controller.js';

const router = Router();

router.post('/send', sendTestEmail);

export default router;
EOF

    for file in ".env" ".env.example"; do
        [[ -f "$file" ]] || touch "$file"

        grep -q "^SMTP_HOST=" "$file" || echo "SMTP_HOST=smtp.gmail.com" >> "$file"
        grep -q "^SMTP_PORT=" "$file" || echo "SMTP_PORT=587" >> "$file"
        grep -q "^SMTP_SECURE=" "$file" || echo "SMTP_SECURE=false" >> "$file"
        grep -q "^SMTP_USER=" "$file" || echo "SMTP_USER=your-email@example.com" >> "$file"
        grep -q "^SMTP_PASS=" "$file" || echo "SMTP_PASS=your-email-password" >> "$file"
        grep -q "^SMTP_FROM=" "$file" || echo "SMTP_FROM=App Name <your-email@example.com>" >> "$file"
        echo "" >> "$file"
    done

    echo "Formatting project code..."
    npm run format

    echo "Email service setup completed successfully!"
    echo "SMTP configuration has been added to your .env files."
    echo "You can now use EmailService to send emails."
}

setup_express_mail() {
    express_mailer
}
