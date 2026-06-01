import fs from 'fs';
import path from 'path';
import multer from 'multer';
import { Request } from 'express';
import { env } from '../config/env';
import { ApiError } from '../utils/ApiError';
import { randomId } from '../utils/crypto';

const uploadRoot = path.resolve(process.cwd(), env.UPLOAD_DIR);
if (!fs.existsSync(uploadRoot)) {
  fs.mkdirSync(uploadRoot, { recursive: true });
}

const storage = multer.diskStorage({
  destination: (_req, _file, cb) => cb(null, uploadRoot),
  filename: (_req, file, cb) => {
    const ext = path.extname(file.originalname).toLowerCase();
    cb(null, `${Date.now()}-${randomId(6)}${ext}`);
  },
});

const ALLOWED_IMAGE = /jpeg|jpg|png|webp|gif/;
const ALLOWED_VIDEO = /mp4|mov|webm|m4v/;

function fileFilter(_req: Request, file: Express.Multer.File, cb: multer.FileFilterCallback) {
  const ext = path.extname(file.originalname).toLowerCase().replace('.', '');
  const isImage = ALLOWED_IMAGE.test(ext) && file.mimetype.startsWith('image/');
  const isVideo = ALLOWED_VIDEO.test(ext) && file.mimetype.startsWith('video/');
  if (isImage || isVideo) return cb(null, true);
  cb(ApiError.badRequest('Only image and video files are allowed') as unknown as Error);
}

export const upload = multer({
  storage,
  fileFilter,
  limits: { fileSize: env.MAX_UPLOAD_MB * 1024 * 1024 },
});

/** Build the public URL for a stored file. */
export function publicUrl(req: Request, filename: string): string {
  const base = `${req.protocol}://${req.get('host')}`;
  return `${base}/${env.UPLOAD_DIR}/${filename}`;
}

export { uploadRoot };
