import { Router } from 'express';
import { requireAuth } from '../../middleware/auth';
import { upload, publicUrl } from '../../middleware/upload';
import { asyncHandler } from '../../utils/asyncHandler';
import { sendCreated } from '../../utils/ApiResponse';
import { ApiError } from '../../utils/ApiError';

const router = Router();

/**
 * Generic single-file upload. Returns a public URL that can be stored on any
 * resource (banner image, avatar, etc.). Multiple endpoints reuse this.
 *   POST /api/v1/upload   (multipart, field: "file")
 */
router.post(
  '/',
  requireAuth,
  upload.single('file'),
  asyncHandler(async (req, res) => {
    if (!req.file) throw ApiError.badRequest('No file uploaded (field "file")');
    return sendCreated(res, { url: publicUrl(req, req.file.filename) }, 'File uploaded');
  }),
);

/** Batch upload (field: "files"), returns an array of URLs. */
router.post(
  '/batch',
  requireAuth,
  upload.array('files', 30),
  asyncHandler(async (req, res) => {
    const files = (req.files as Express.Multer.File[]) ?? [];
    if (files.length === 0) throw ApiError.badRequest('No files uploaded (field "files")');
    return sendCreated(
      res,
      { urls: files.map((f) => publicUrl(req, f.filename)) },
      'Files uploaded',
    );
  }),
);

export default router;
