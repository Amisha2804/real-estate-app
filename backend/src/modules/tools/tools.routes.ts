import { Router } from 'express';
import { emiCalculator } from './tools.controller';

const router = Router();

router.get('/emi-calculator', emiCalculator);

export default router;
