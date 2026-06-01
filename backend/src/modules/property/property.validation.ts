import { z } from 'zod';
import {
  FurnishingStatus,
  ListingType,
  PropertyStatus,
  PropertyType,
} from '@prisma/client';

const listingType = z.nativeEnum(ListingType);
const propertyType = z.nativeEnum(PropertyType);
const furnishing = z.nativeEnum(FurnishingStatus);

export const createPropertySchema = z.object({
  body: z.object({
    title: z.string().trim().min(5).max(150),
    description: z.string().trim().min(20).max(5000),
    listingType,
    propertyType,
    price: z.coerce.number().positive(),
    pricePerSqft: z.coerce.number().positive().optional(),
    maintenanceFee: z.coerce.number().min(0).optional(),
    currency: z.string().trim().length(3).optional(),
    isNegotiable: z.boolean().optional(),
    areaSqft: z.coerce.number().positive(),
    plotAreaSqft: z.coerce.number().positive().optional(),
    bedrooms: z.coerce.number().int().min(0).max(50).optional(),
    bathrooms: z.coerce.number().int().min(0).max(50).optional(),
    balconies: z.coerce.number().int().min(0).max(20).optional(),
    floorNumber: z.coerce.number().int().optional(),
    totalFloors: z.coerce.number().int().min(0).optional(),
    furnishing: furnishing.optional(),
    ageYears: z.coerce.number().int().min(0).max(200).optional(),
    facing: z.string().trim().max(30).optional(),
    availableFrom: z.coerce.date().optional(),
    amenities: z.array(z.string().trim().max(50)).max(40).optional(),
    addressLine: z.string().trim().min(3).max(200),
    locality: z.string().trim().max(120).optional(),
    city: z.string().trim().min(1).max(80),
    state: z.string().trim().min(1).max(80),
    country: z.string().trim().max(80).optional(),
    postalCode: z.string().trim().max(20).optional(),
    latitude: z.coerce.number().min(-90).max(90).optional(),
    longitude: z.coerce.number().min(-180).max(180).optional(),
    categoryId: z.string().optional(),
    imageUrls: z.array(z.string().url()).max(30).optional(),
    videoUrls: z.array(z.string().url()).max(10).optional(),
  }),
});

export const updatePropertySchema = z.object({
  params: z.object({ id: z.string().min(1) }),
  body: createPropertySchema.shape.body.partial(),
});

export const searchQuerySchema = z.object({
  query: z.object({
    q: z.string().trim().optional(),
    listingType: listingType.optional(),
    propertyType: propertyType.optional(),
    city: z.string().trim().optional(),
    state: z.string().trim().optional(),
    locality: z.string().trim().optional(),
    minPrice: z.coerce.number().optional(),
    maxPrice: z.coerce.number().optional(),
    bedrooms: z.coerce.number().int().optional(),
    bathrooms: z.coerce.number().int().optional(),
    minArea: z.coerce.number().optional(),
    maxArea: z.coerce.number().optional(),
    furnishing: furnishing.optional(),
    amenities: z.string().optional(), // comma-separated
    categoryId: z.string().optional(),
    categorySlug: z.string().optional(),
    agentId: z.string().optional(),
    isFeatured: z.enum(['true', 'false']).optional(),
    lat: z.coerce.number().optional(),
    lng: z.coerce.number().optional(),
    radiusKm: z.coerce.number().positive().max(500).optional(),
    sort: z.enum(['newest', 'price_asc', 'price_desc', 'popular', 'area_desc']).optional(),
    page: z.coerce.number().int().optional(),
    limit: z.coerce.number().int().optional(),
  }),
});

export const idParam = z.object({ params: z.object({ id: z.string().min(1) }) });
export const slugParam = z.object({ params: z.object({ slug: z.string().min(1) }) });

export const addImageUrlsSchema = z.object({
  params: z.object({ id: z.string().min(1) }),
  body: z.object({ urls: z.array(z.string().url()).min(1).max(30) }),
});

export const addVideoSchema = z.object({
  params: z.object({ id: z.string().min(1) }),
  body: z.object({
    url: z.string().url(),
    thumbnailUrl: z.string().url().optional(),
    title: z.string().trim().max(120).optional(),
  }),
});

export const statusUpdateSchema = z.object({
  params: z.object({ id: z.string().min(1) }),
  body: z.object({
    status: z.nativeEnum(PropertyStatus),
    rejectionReason: z.string().trim().max(500).optional(),
  }),
});
