$express_project_pdf_service_content = @'
import puppeteer from 'puppeteer';
import type { PDFOptions } from 'puppeteer';
import ejs from 'ejs';
import path from 'path';
import fs from 'fs';
import { randomUUID } from 'crypto';

interface PdfTemplateOptions {
    template: string;
    variables?: Record<string, unknown>;
    format?: string;
}

export class PdfService {
    static async renderTemplate(
        template: string,
        variables: Record<string, unknown> = {},
    ): Promise<string> {
        const templatePath = path.join(
            process.cwd(),
            'app',
            'templates',
            `${template}.ejs`,
        );

        if (!fs.existsSync(templatePath)) {
            throw new Error(`Template "${template}.ejs" not found`);
        }

        return ejs.renderFile(templatePath, { ...variables });
    }

    static async generateFromTemplate({
        template,
        variables = {},
        format,
    }: PdfTemplateOptions): Promise<Buffer> {
        const html = await PdfService.renderTemplate(template, variables);
        return PdfService.generateFromHtml(html, format);
    }

    static async generateFromHtml(
        html: string,
        format?: string,
    ): Promise<Buffer> {
        const browser = await puppeteer.launch({
            headless: true,
            args: ['--no-sandbox', '--disable-setuid-sandbox'],
        });

        try {
            const page = await browser.newPage();
            await page.setContent(html, { waitUntil: 'domcontentloaded' });

            const pdf = await page.pdf({
                format: PdfService.normalizeFormat(format),
                printBackground: true,
                margin: {
                    top: '1cm',
                    bottom: '1cm',
                    left: '1cm',
                    right: '1cm',
                },
            });

            return Buffer.from(pdf);
        } finally {
            await browser.close();
        }
    }

    static async save(pdfBuffer: Buffer): Promise<string> {
        const dir = process.env.PDF_DIR || 'private/pdf';
        const outDir = path.join(process.cwd(), dir);

        if (!fs.existsSync(outDir)) {
            fs.mkdirSync(outDir, { recursive: true });
        }

        const filename = `document-${Date.now()}-${randomUUID()}.pdf`;
        const filePath = path.join(outDir, filename);

        fs.writeFileSync(filePath, pdfBuffer);
        return filePath;
    }

    private static normalizeFormat(format?: string): PDFOptions['format'] {
        const value = (format || process.env.PDF_FORMAT || 'A4').toLowerCase();
        return value as PDFOptions['format'];
    }
}
'@

$express_project_pdf_invoice_template_content = @'
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8" />
        <title><%= title %></title>
        <meta name="viewport" content="width=device-width, initial-scale=1.0" />
        <style>
            * {
                box-sizing: border-box;
            }
            body {
                font-family: Arial, Helvetica, sans-serif;
                color: #1f2937;
                margin: 0;
                padding: 32px;
            }
            h1 {
                margin: 0 0 4px 0;
                font-size: 24px;
                color: #111827;
            }
            .meta {
                margin: 0 0 24px 0;
                font-size: 13px;
                color: #6b7280;
            }
            .client {
                margin-bottom: 24px;
                font-size: 14px;
            }
            .client strong {
                display: block;
                font-size: 16px;
            }
            table {
                width: 100%;
                border-collapse: collapse;
                margin-bottom: 24px;
            }
            th,
            td {
                padding: 10px 12px;
                border-bottom: 1px solid #e5e7eb;
                text-align: left;
                font-size: 14px;
            }
            th {
                background-color: #f3f4f6;
                font-size: 12px;
                letter-spacing: 0.05em;
                text-transform: uppercase;
                color: #374151;
            }
            tfoot td {
                border-bottom: none;
            }
            .total-label {
                text-align: right;
            }
            .total {
                font-size: 18px;
                font-weight: bold;
                color: #111827;
            }
        </style>
    </head>
    <body>
        <h1><%= title %></h1>
        <p class="meta">Invoice n° <%= invoiceNumber %> — <%= date %></p>

        <div class="client">
            <strong><%= client.name %></strong>
            <span><%= client.email %></span>
        </div>

        <table>
            <thead>
                <tr>
                    <th>Label</th>
                    <th>Qty</th>
                    <th>Unit price</th>
                    <th>Total</th>
                </tr>
            </thead>
            <tbody>
                <% items.forEach((item) => { %>
                    <tr>
                        <td><%= item.label %></td>
                        <td><%= item.quantity %></td>
                        <td><%= item.price %> €</td>
                        <td><%= item.quantity * item.price %> €</td>
                    </tr>
                <% }) %>
            </tbody>
            <tfoot>
                <tr>
                    <td colspan="3" class="total-label">Total</td>
                    <td class="total"><%= total %> €</td>
                </tr>
            </tfoot>
        </table>
    </body>
</html>
'@

$express_project_pdf_controller_content = @'
import type { Request, Response } from 'express';
import { PdfService } from '../services/pdf.service.js';
import { success, error } from '../services/response.service.js';

export const generatePdf = async (
    req: Request,
    res: Response,
): Promise<Response> => {
    const { template, format, filename, ...variables } = req.body as Record<
        string,
        unknown
    >;

    const rawHtml = (template as string | undefined)?.trim();
    const isRawHtml = typeof rawHtml === 'string' && rawHtml.startsWith('<');

    try {
        const pdfBuffer = isRawHtml
            ? await PdfService.generateFromHtml(rawHtml, format as string)
            : await PdfService.generateFromTemplate({
                  template: rawHtml || 'invoice',
                  format: format as string,
                  variables,
              });

        res.setHeader('Content-Type', 'application/pdf');
        res.setHeader(
            'Content-Disposition',
            `attachment; filename="${(filename as string) || 'document.pdf'}"`,
        );

        return res.send(pdfBuffer);
    } catch (err) {
        console.error('PdfController error:', err);
        return error(res, 'Failed to generate PDF');
    }
};

export const savePdf = async (
    req: Request,
    res: Response,
): Promise<Response> => {
    const { template, format, ...variables } = req.body as Record<
        string,
        unknown
    >;

    try {
        const pdfBuffer = await PdfService.generateFromTemplate({
            template: (template as string) || 'invoice',
            format: format as string,
            variables,
        });

        const filePath = await PdfService.save(pdfBuffer);

        return success(res, { path: filePath }, 'PDF generated successfully');
    } catch (err) {
        console.error('PdfController error:', err);
        return error(res, 'Failed to generate PDF');
    }
};
'@

$express_project_pdf_route_content = @'
import { Router } from 'express';
import { generatePdf, savePdf } from '../../controllers/pdf.controller.js';

const router = Router();

router.post('/generate', generatePdf);
router.post('/save', savePdf);

export default router;
'@

function Express-Pdf {
    if (-Not (Test-Path "package.json")) {
        Write-Host "package.json not found. Run this inside a Node.js project."
        exit 1
    }

    if (-Not (Test-Path "app/services/response.service.ts")) {
        Write-Host "response.service.ts not found. Run New-Express first to generate the base project."
        exit 1
    }

    Write-Host "Installing PDF dependencies..."
    npm install ejs puppeteer@^24
    npm install -D @types/ejs @types/express

    $dirs = @(
        "app/services",
        "app/controllers",
        "app/routes/groups",
        "app/templates",
        "private/pdf"
    )
    foreach ($d in $dirs) { if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null } }

    Set-Content "app/services/pdf.service.ts" -Value $express_project_pdf_service_content -Encoding UTF8
    Set-Content "app/templates/invoice.ejs" -Value $express_project_pdf_invoice_template_content -Encoding UTF8
    Set-Content "app/controllers/pdf.controller.ts" -Value $express_project_pdf_controller_content -Encoding UTF8
    Set-Content "app/routes/groups/pdf.ts" -Value $express_project_pdf_route_content -Encoding UTF8

    $files = @(".env", ".env.example")
    $pdf_vars = @{
        "PDF_FORMAT" = "A4"
        "PDF_DIR" = "private/pdf"
    }

    foreach ($file in $files) {
        if (-Not (Test-Path $file)) {
            New-Item -ItemType File -Path $file | Out-Null
        }

        $content = Get-Content $file -Raw

        foreach ($key in $pdf_vars.Keys) {
            if ($content -notmatch "(?m)^$key=") {
                Add-Content -Path $file -Value "`n$key=$($pdf_vars[$key])"
            }
        }
        Add-Content -Path $file -Value "`n"
    }

    $gitignore = ".gitignore"
    if (Test-Path $gitignore) {
        $content = Get-Content $gitignore -Raw
        if ($content -notmatch "(?m)^private/?") {
            Add-Content -Path $gitignore -Value "`nprivate"
        }
    }

    Write-Host "Formatting project code..."
    npm run format

    Write-Host "PDF setup completed successfully!"
    Write-Host "PdfService is ready (EJS templates + Puppeteer)."
    Write-Host "Use PdfService.generateFromTemplate() to render a PDF."
}

function Setup-Express-Pdf {
    Express-Pdf
}
