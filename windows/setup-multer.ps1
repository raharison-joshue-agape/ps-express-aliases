$express_project_multer_service_content = @'
import multer from 'multer';
import path from 'path';
import fs from 'fs';
import { randomUUID } from 'crypto';
import type { Request } from 'express';

type DestinationCallback = (error: Error | null, destination: string) => void;

const ensureDirExists = (dirPath: string): void => {
    if (!fs.existsSync(dirPath)) {
        fs.mkdirSync(dirPath, { recursive: true });
    }
};

const generateUniqueName = (originalName: string): string =>
    `${Date.now()}-${randomUUID()}${path.extname(originalName).toLowerCase()}`;

const createStorage = (
    destination: (req: Request, file: Express.Multer.File, cb: DestinationCallback) => void,
) =>
    multer.diskStorage({
        destination,
        filename: (_req, file, cb) => cb(null, generateUniqueName(file.originalname)),
    });

const IMAGE_EXT = /\.(jpeg|jpg|png|gif)$/;
const DOC_EXT = /\.(pdf|doc|docx|xls|xlsx)$/;

const IMAGE_MIME = ['image/jpeg', 'image/png', 'image/gif'];

const DOC_MIME = [
    'application/pdf',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
];

const isImage = (file: Express.Multer.File): boolean =>
    IMAGE_EXT.test(path.extname(file.originalname).toLowerCase()) && IMAGE_MIME.includes(file.mimetype);

const isDocument = (file: Express.Multer.File): boolean =>
    DOC_EXT.test(path.extname(file.originalname).toLowerCase()) && DOC_MIME.includes(file.mimetype);

const makeFileFilter = (
    predicate: (file: Express.Multer.File) => boolean,
    message: string,
) =>
    (_req: Request, file: Express.Multer.File, cb: multer.FileFilterCallback): void => {
        if (predicate(file)) {
            cb(null, true);
        } else {
            cb(new Error(message));
        }
    };

const toImagesDir = (_req: Request, _file: Express.Multer.File, cb: DestinationCallback): void => {
    const dir = path.join(process.cwd(), 'private/images');
    ensureDirExists(dir);
    cb(null, dir);
};

const toDocsDir = (_req: Request, _file: Express.Multer.File, cb: DestinationCallback): void => {
    const dir = path.join(process.cwd(), 'private/docs');
    ensureDirExists(dir);
    cb(null, dir);
};

const toFilesDir = (_req: Request, file: Express.Multer.File, cb: DestinationCallback): void => {
    const kind = isImage(file) ? 'images' : 'docs';
    const dir = path.join(process.cwd(), 'private/files', kind, file.fieldname);
    ensureDirExists(dir);
    cb(null, dir);
};

export const uploadImage = multer({
    storage: createStorage(toImagesDir),
    fileFilter: makeFileFilter(isImage, 'Only image files (jpeg, jpg, png, gif) are allowed'),
    limits: { fileSize: 5 * 1024 * 1024 },
});

export const uploadDocs = multer({
    storage: createStorage(toDocsDir),
    fileFilter: makeFileFilter(isDocument, 'Only document files (pdf, doc, docx, xls, xlsx) are allowed'),
    limits: { fileSize: 5 * 1024 * 1024 },
});

export const uploadFiles = multer({
    storage: createStorage(toFilesDir),
    fileFilter: makeFileFilter(
        (file) => isImage(file) || isDocument(file),
        'File type not allowed',
    ),
    limits: { fileSize: 10 * 1024 * 1024 },
});
'@

$express_project_multer_controller_content = @'
import path from 'path';
import fs from 'fs';
import type { Request, Response } from 'express';
import { success, error } from '../services/response.service.js';

export const getImage = (req: Request, res: Response): Response | void => {
    const filename = req.params.filename;

    if (typeof filename !== 'string' || !filename) {
        return error(res, 'Filename is required', 400);
    }

    const safeName = path.basename(filename);
    const filePath = path.join(process.cwd(), 'private/images', safeName);

    if (!fs.existsSync(filePath)) {
        return error(res, 'Image not found', 404);
    }

    res.sendFile(filePath);
};

export const updateImage = (req: Request, res: Response): Response => {
    if (!req.file) {
        return error(res, 'Image file is required', 400);
    }

    const imageUrl = `${req.protocol}://${req.get('host')}/api/v1/multer/image/${req.file.filename}`;

    return success(res, { imageUrl }, 'Image uploaded successfully');
};
'@

$express_project_upload_router_content = @'
import { Router } from 'express';
import { getImage, updateImage } from '../../controllers/multer.controller.js';
import { uploadImage } from '../../services/multer.service.js';

const router = Router();

router.get('/image/:filename', getImage);

router.put(
    '/image/update',
    uploadImage.single('image'),
    updateImage,
);

export default router;
'@

function Express-Multer {
    if (-Not (Test-Path "package.json")) {
        Write-Host "package.json not found. Run this inside a Node.js project."
        exit 1
    }

    if (-Not (Test-Path "app/services/response.service.ts")) {
        Write-Host "response.service.ts not found. Run New-Express first to generate the base project."
        exit 1
    }

    Write-Host "Installing Multer..."
    npm install multer
    npm install -D @types/multer @types/express

    $dirs = @(
        "app/services",
        "app/controllers",
        "app/routes/groups",
        "private"
    )
    foreach ($d in $dirs) { if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d -Force | Out-Null } }

    Set-Content "app/services/multer.service.ts" -Value $express_project_multer_service_content -Encoding UTF8
    Set-Content "app/controllers/multer.controller.ts" -Value $express_project_multer_controller_content -Encoding UTF8
    Set-Content "app/routes/groups/multer.ts" -Value $express_project_upload_router_content -Encoding UTF8

    $gitignore = ".gitignore"
    if (Test-Path $gitignore) {
        $content = Get-Content $gitignore -Raw
        if ($content -notmatch "(?m)^private/?") {
            Add-Content -Path $gitignore -Value "`nprivate"
        }
    }

    Write-Host "Formatting project code..."
    npm run format

    Write-Host "Multer setup completed successfully!"
    Write-Host "File upload service is ready (images & documents)."
    Write-Host "Use /api/v1/multer/image/update to upload files."
}

function Setup-Express-Multer {
    Express-Multer
}
