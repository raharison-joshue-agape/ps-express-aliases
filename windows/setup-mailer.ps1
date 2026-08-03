$express_project_email_service_content = @'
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
'@

$express_project_example_template_content = @'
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
'@

$express_project_email_controller_content = @'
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
'@

$express_project_email_route_content = @'
import { Router } from 'express';
import { sendTestEmail } from '../../controllers/email.controller.js';

const router = Router();

router.post('/send', sendTestEmail);

export default router;
'@

function Express-Mailer {
    if (-Not (Test-Path "package.json")) {
        Write-Host "package.json not found. Run this inside a Node.js project."
        exit 1
    }

    if (-Not (Test-Path "app/services/response.service.ts")) {
        Write-Host "response.service.ts not found. Run New-Express first to generate the base project."
        exit 1
    }

    Write-Host "Installing email dependencies..."
    npm install nodemailer ejs
    npm install -D @types/nodemailer @types/ejs @types/express

    $dirs = @(
        "app/services",
        "app/controllers",
        "app/routes/groups",
        "app/templates"
    )
    foreach ($d in $dirs) { if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null } }

    Set-Content "app/services/email.service.ts" -Value $express_project_email_service_content -Encoding UTF8
    Set-Content "app/templates/example.ejs" -Value $express_project_example_template_content -Encoding UTF8
    Set-Content "app/controllers/email.controller.ts" -Value $express_project_email_controller_content -Encoding UTF8
    Set-Content "app/routes/groups/email.ts" -Value $express_project_email_route_content -Encoding UTF8

    $files = @(".env", ".env.example")
    $smtp_vars = @{
        "SMTP_HOST" = "smtp.gmail.com"
        "SMTP_PORT" = "587"
        "SMTP_SECURE" = "false"
        "SMTP_USER" = "your-email@example.com"
        "SMTP_PASS" = "your-email-password"
        "SMTP_FROM" = '"App Name <your-email@example.com>"'
    }

    foreach ($file in $files) {
        if (-Not (Test-Path $file)) {
            New-Item -ItemType File -Path $file | Out-Null
        }

        $content = Get-Content $file -Raw

        foreach ($key in $smtp_vars.Keys) {
            if ($content -notmatch "(?m)^$key=") {
                Add-Content -Path $file -Value "`n$key=$($smtp_vars[$key])"
            }
        }
        Add-Content -Path $file -Value "`n"
    }

    Write-Host "Formatting project code..."
    npm run format

    Write-Host "Email service setup completed successfully!"
    Write-Host "SMTP configuration has been added to your .env files."
    Write-Host "You can now use EmailService to send emails."
}

function Setup-Express-Mail {
    Express-Mailer
}
