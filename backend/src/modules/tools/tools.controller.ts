import { z } from 'zod';
import { Request, Response } from 'express';
import { asyncHandler } from '../../utils/asyncHandler';
import { sendSuccess } from '../../utils/ApiResponse';
import { ApiError } from '../../utils/ApiError';

const emiSchema = z.object({
  principal: z.coerce.number().positive(),
  annualRate: z.coerce.number().min(0).max(100),
  tenureMonths: z.coerce.number().int().min(1).max(600),
  downPayment: z.coerce.number().min(0).optional(),
});

/**
 * Standard reducing-balance EMI:
 *   EMI = P·r·(1+r)^n / ((1+r)^n − 1)
 * where r is the monthly rate and n the number of months.
 */
export const emiCalculator = asyncHandler(async (req: Request, res: Response) => {
  const parsed = emiSchema.safeParse(req.query);
  if (!parsed.success) {
    throw ApiError.badRequest('Invalid EMI parameters', parsed.error.flatten().fieldErrors);
  }
  const { annualRate, tenureMonths } = parsed.data;
  const principal = parsed.data.principal - (parsed.data.downPayment ?? 0);

  if (principal <= 0) throw ApiError.badRequest('Loan amount must be greater than zero');

  const monthlyRate = annualRate / 12 / 100;

  let emi: number;
  if (monthlyRate === 0) {
    emi = principal / tenureMonths;
  } else {
    const factor = Math.pow(1 + monthlyRate, tenureMonths);
    emi = (principal * monthlyRate * factor) / (factor - 1);
  }

  const totalPayment = emi * tenureMonths;
  const totalInterest = totalPayment - principal;

  const round = (n: number) => Math.round(n * 100) / 100;

  return sendSuccess(
    res,
    {
      loanAmount: round(principal),
      monthlyEmi: round(emi),
      totalInterest: round(totalInterest),
      totalPayment: round(totalPayment),
      tenureMonths,
      annualRate,
      breakdown: {
        principalShare: round((principal / totalPayment) * 100),
        interestShare: round((totalInterest / totalPayment) * 100),
      },
    },
    'EMI calculated',
  );
});
