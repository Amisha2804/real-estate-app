export interface PaginationParams {
  page: number;
  limit: number;
  skip: number;
}

export function getPagination(query: {
  page?: unknown;
  limit?: unknown;
}): PaginationParams {
  let page = Number.parseInt(String(query.page ?? '1'), 10);
  let limit = Number.parseInt(String(query.limit ?? '20'), 10);

  if (!Number.isFinite(page) || page < 1) page = 1;
  if (!Number.isFinite(limit) || limit < 1) limit = 20;
  if (limit > 100) limit = 100; // hard cap to protect the DB

  return { page, limit, skip: (page - 1) * limit };
}

export function buildMeta(total: number, page: number, limit: number) {
  return {
    total,
    page,
    limit,
    totalPages: Math.max(1, Math.ceil(total / limit)),
  };
}
