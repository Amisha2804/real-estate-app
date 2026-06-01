/* eslint-disable no-console */
import {
  BannerPosition,
  FurnishingStatus,
  ListingType,
  PrismaClient,
  PropertyStatus,
  PropertyType,
  Role,
  SubscriptionInterval,
} from '@prisma/client';
import bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

const PASSWORD = 'Password123';

function img(seed: string) {
  return `https://picsum.photos/seed/${seed}/1200/800`;
}

const AMENITIES = [
  'Parking',
  'Lift',
  'Power Backup',
  'Gym',
  'Swimming Pool',
  'Club House',
  'Security',
  '24x7 Water',
  'Park',
  'Gas Pipeline',
  'CCTV',
  'Kids Play Area',
];

function pickAmenities(n: number) {
  return [...AMENITIES].sort(() => 0.5 - Math.random()).slice(0, n);
}

async function main() {
  console.log('🌱 Seeding EstateHub...');
  const passwordHash = await bcrypt.hash(PASSWORD, 10);

  // ── Clean (dev only) ──
  await prisma.$transaction([
    prisma.message.deleteMany(),
    prisma.conversation.deleteMany(),
    prisma.lead.deleteMany(),
    prisma.visit.deleteMany(),
    prisma.favorite.deleteMany(),
    prisma.recentlyViewed.deleteMany(),
    prisma.propertyImage.deleteMany(),
    prisma.propertyVideo.deleteMany(),
    prisma.review.deleteMany(),
    prisma.property.deleteMany(),
    prisma.subscription.deleteMany(),
    prisma.subscriptionPlan.deleteMany(),
    prisma.banner.deleteMany(),
    prisma.notification.deleteMany(),
    prisma.fcmToken.deleteMany(),
    prisma.otp.deleteMany(),
    prisma.refreshToken.deleteMany(),
    prisma.agentProfile.deleteMany(),
    prisma.category.deleteMany(),
    prisma.user.deleteMany(),
  ]);

  // ── Admin ──
  const admin = await prisma.user.create({
    data: {
      role: Role.ADMIN,
      fullName: 'EstateHub Admin',
      email: 'admin@estatehub.app',
      phone: '+911000000001',
      passwordHash,
      isPhoneVerified: true,
      isEmailVerified: true,
    },
  });

  // ── Categories ──
  const categoryData = [
    { name: 'Apartments', icon: 'apartment', sortOrder: 1 },
    { name: 'Villas', icon: 'villa', sortOrder: 2 },
    { name: 'Plots', icon: 'landscape', sortOrder: 3 },
    { name: 'Commercial', icon: 'store', sortOrder: 4 },
    { name: 'Independent Houses', icon: 'house', sortOrder: 5 },
    { name: 'Office Spaces', icon: 'business', sortOrder: 6 },
  ];
  const categories = await Promise.all(
    categoryData.map((c) =>
      prisma.category.create({
        data: { ...c, slug: c.name.toLowerCase().replace(/\s+/g, '-') },
      }),
    ),
  );
  const catBySlug = Object.fromEntries(categories.map((c) => [c.slug, c]));

  // ── Subscription plans ──
  await prisma.subscriptionPlan.createMany({
    data: [
      {
        name: 'Starter',
        slug: 'starter',
        priceCents: 0,
        interval: SubscriptionInterval.MONTH,
        listingLimit: 3,
        features: ['Up to 3 active listings', 'Basic analytics', 'Email support'],
        sortOrder: 1,
      },
      {
        name: 'Professional',
        slug: 'professional',
        priceCents: 99900,
        interval: SubscriptionInterval.MONTH,
        listingLimit: 25,
        features: ['Up to 25 listings', 'Featured listings', 'Lead management', 'Priority support'],
        sortOrder: 2,
      },
      {
        name: 'Enterprise',
        slug: 'enterprise',
        priceCents: 299900,
        interval: SubscriptionInterval.MONTH,
        listingLimit: 1000,
        features: ['Unlimited listings', 'Top placement', 'Advanced analytics', 'Dedicated manager'],
        sortOrder: 3,
      },
    ],
  });

  // ── Banners ──
  await prisma.banner.createMany({
    data: [
      {
        title: 'Find your dream home',
        imageUrl: img('banner-home'),
        position: BannerPosition.HOME_TOP,
        sortOrder: 1,
      },
      {
        title: 'Zero brokerage this season',
        imageUrl: img('banner-offer'),
        position: BannerPosition.HOME_MIDDLE,
        sortOrder: 2,
      },
    ],
  });

  // ── Agents ──
  const agentsSeed = [
    { fullName: 'Aarav Mehta', phone: '+919100000001', agency: 'Mehta Realty', city: 'Mumbai', verified: true },
    { fullName: 'Diya Sharma', phone: '+919100000002', agency: 'Sharma Estates', city: 'Bengaluru', verified: true },
    { fullName: 'Kabir Nair', phone: '+919100000003', agency: 'Nair Properties', city: 'Pune', verified: false },
  ];
  const agents = await Promise.all(
    agentsSeed.map((a, i) =>
      prisma.user.create({
        data: {
          role: Role.AGENT,
          fullName: a.fullName,
          email: `agent${i + 1}@estatehub.app`,
          phone: a.phone,
          passwordHash,
          isPhoneVerified: true,
          avatarUrl: img(`agent-${i}`),
          agentProfile: {
            create: {
              agencyName: a.agency,
              city: a.city,
              experienceYears: 3 + i * 2,
              about: `${a.fullName} is a trusted real-estate professional in ${a.city}.`,
              isVerified: a.verified,
              verifiedAt: a.verified ? new Date() : null,
              verifiedById: a.verified ? admin.id : null,
              ratingAvg: 4 + Math.random(),
              ratingCount: 10 + i * 5,
            },
          },
        },
      }),
    ),
  );

  // ── Regular users ──
  const users = await Promise.all(
    ['Ishaan Gupta', 'Ananya Rao', 'Vivaan Patel'].map((name, i) =>
      prisma.user.create({
        data: {
          role: Role.USER,
          fullName: name,
          email: `user${i + 1}@estatehub.app`,
          phone: `+919200000000${i + 1}`,
          passwordHash,
          isPhoneVerified: true,
          avatarUrl: img(`user-${i}`),
        },
      }),
    ),
  );

  // ── Properties ──
  type PSeed = {
    title: string;
    type: PropertyType;
    listing: ListingType;
    catSlug: string;
    price: number;
    area: number;
    beds?: number;
    baths?: number;
    city: string;
    state: string;
    locality: string;
    lat: number;
    lng: number;
    featured?: boolean;
  };

  const propertySeeds: PSeed[] = [
    { title: '3 BHK Sea-facing Apartment in Bandra', type: PropertyType.APARTMENT, listing: ListingType.SALE, catSlug: 'apartments', price: 42500000, area: 1450, beds: 3, baths: 3, city: 'Mumbai', state: 'Maharashtra', locality: 'Bandra West', lat: 19.0606, lng: 72.8365, featured: true },
    { title: 'Luxury 4 BHK Villa with Private Pool', type: PropertyType.VILLA, listing: ListingType.SALE, catSlug: 'villas', price: 78000000, area: 3800, beds: 4, baths: 5, city: 'Bengaluru', state: 'Karnataka', locality: 'Whitefield', lat: 12.9698, lng: 77.7499, featured: true },
    { title: 'Modern 2 BHK for Rent near Metro', type: PropertyType.APARTMENT, listing: ListingType.RENT, catSlug: 'apartments', price: 38000, area: 980, beds: 2, baths: 2, city: 'Pune', state: 'Maharashtra', locality: 'Hinjewadi', lat: 18.5912, lng: 73.738 },
    { title: 'Residential Plot in Gated Community', type: PropertyType.PLOT, listing: ListingType.SALE, catSlug: 'plots', price: 9500000, area: 2400, city: 'Hyderabad', state: 'Telangana', locality: 'Kokapet', lat: 17.4065, lng: 78.3403 },
    { title: 'Premium Office Space, Cyber City', type: PropertyType.OFFICE, listing: ListingType.RENT, catSlug: 'office-spaces', price: 250000, area: 5000, city: 'Gurugram', state: 'Haryana', locality: 'DLF Cyber City', lat: 28.4945, lng: 77.0886, featured: true },
    { title: 'Cozy 1 BHK Studio Apartment', type: PropertyType.STUDIO, listing: ListingType.RENT, catSlug: 'apartments', price: 18000, area: 520, beds: 1, baths: 1, city: 'Bengaluru', state: 'Karnataka', locality: 'Koramangala', lat: 12.9352, lng: 77.6245 },
    { title: 'Independent House with Garden', type: PropertyType.INDEPENDENT_HOUSE, listing: ListingType.SALE, catSlug: 'independent-houses', price: 16500000, area: 2100, beds: 3, baths: 3, city: 'Chennai', state: 'Tamil Nadu', locality: 'Anna Nagar', lat: 13.0876, lng: 80.21 },
    { title: 'Retail Shop on Main Road', type: PropertyType.SHOP, listing: ListingType.SALE, catSlug: 'commercial', price: 12000000, area: 650, city: 'Mumbai', state: 'Maharashtra', locality: 'Andheri East', lat: 19.1136, lng: 72.8697 },
    { title: 'Spacious 3 BHK in Tech Park Vicinity', type: PropertyType.APARTMENT, listing: ListingType.SALE, catSlug: 'apartments', price: 11800000, area: 1620, beds: 3, baths: 2, city: 'Pune', state: 'Maharashtra', locality: 'Baner', lat: 18.5590, lng: 73.7868 },
    { title: 'Hilltop Farmhouse Retreat', type: PropertyType.FARMHOUSE, listing: ListingType.SALE, catSlug: 'villas', price: 35000000, area: 8000, beds: 5, baths: 4, city: 'Lonavala', state: 'Maharashtra', locality: 'Tungarli', lat: 18.7654, lng: 73.4 },
    { title: 'Penthouse with Panoramic City View', type: PropertyType.PENTHOUSE, listing: ListingType.SALE, catSlug: 'apartments', price: 62000000, area: 3200, beds: 4, baths: 4, city: 'Bengaluru', state: 'Karnataka', locality: 'Indiranagar', lat: 12.9719, lng: 77.6412, featured: true },
    { title: 'Affordable 2 BHK for First-time Buyers', type: PropertyType.APARTMENT, listing: ListingType.SALE, catSlug: 'apartments', price: 5400000, area: 860, beds: 2, baths: 2, city: 'Hyderabad', state: 'Telangana', locality: 'Miyapur', lat: 17.4969, lng: 78.3716 },
  ];

  const createdProperties = [];
  for (let i = 0; i < propertySeeds.length; i++) {
    const p = propertySeeds[i];
    const agent = agents[i % agents.length];
    const property = await prisma.property.create({
      data: {
        slug: `${p.title.toLowerCase().replace(/[^a-z0-9]+/g, '-').slice(0, 50)}-${i}`,
        title: p.title,
        description: `${p.title}. A wonderful ${p.type
          .toLowerCase()
          .replace(/_/g, ' ')} located in ${p.locality}, ${p.city}. This property offers excellent connectivity, modern amenities and great value. Perfect for families and professionals alike.`,
        listingType: p.listing,
        propertyType: p.type,
        status: PropertyStatus.APPROVED,
        approvedAt: new Date(),
        approvedById: admin.id,
        isVerified: true,
        isFeatured: Boolean(p.featured),
        price: p.price,
        currency: 'INR',
        areaSqft: p.area,
        bedrooms: p.beds,
        bathrooms: p.baths,
        balconies: p.beds ? Math.min(p.beds, 2) : 0,
        furnishing: i % 3 === 0 ? FurnishingStatus.FURNISHED : FurnishingStatus.SEMI_FURNISHED,
        ageYears: i % 5,
        facing: ['East', 'West', 'North', 'South'][i % 4],
        amenities: pickAmenities(5 + (i % 4)),
        addressLine: `${100 + i}, ${p.locality}`,
        locality: p.locality,
        city: p.city,
        state: p.state,
        postalCode: `${400000 + i * 11}`,
        latitude: p.lat,
        longitude: p.lng,
        viewsCount: Math.floor(Math.random() * 800),
        agentId: agent.id,
        categoryId: catBySlug[p.catSlug]?.id,
        images: {
          create: [0, 1, 2, 3].map((n) => ({
            url: img(`prop-${i}-${n}`),
            isPrimary: n === 0,
            sortOrder: n,
          })),
        },
        videos:
          i % 4 === 0
            ? { create: [{ url: 'https://www.w3schools.com/html/mov_bbb.mp4', title: 'Walkthrough' }] }
            : undefined,
      },
    });
    createdProperties.push(property);
  }

  // ── Favorites, leads, a conversation ──
  await prisma.favorite.createMany({
    data: [
      { userId: users[0].id, propertyId: createdProperties[0].id },
      { userId: users[0].id, propertyId: createdProperties[1].id },
      { userId: users[1].id, propertyId: createdProperties[4].id },
    ],
  });

  await prisma.lead.createMany({
    data: [
      {
        agentId: agents[0].id,
        propertyId: createdProperties[0].id,
        userId: users[0].id,
        name: users[0].fullName,
        phone: users[0].phone,
        message: 'Is this still available? Can I schedule a visit?',
      },
      {
        agentId: agents[1].id,
        propertyId: createdProperties[1].id,
        name: 'Walk-in Enquiry',
        phone: '+919300000001',
        message: 'Interested in the villa, please call.',
      },
    ],
  });

  const convo = await prisma.conversation.create({
    data: {
      buyerId: users[0].id,
      agentId: agents[0].id,
      propertyId: createdProperties[0].id,
      lastMessage: 'Sure, you can visit this weekend.',
      lastMessageAt: new Date(),
    },
  });
  await prisma.message.createMany({
    data: [
      { conversationId: convo.id, senderId: users[0].id, content: 'Hi, is the Bandra apartment available?' },
      { conversationId: convo.id, senderId: agents[0].id, content: 'Yes it is! Would you like a visit?' },
      { conversationId: convo.id, senderId: users[0].id, content: 'Yes, this weekend works.' },
      { conversationId: convo.id, senderId: agents[0].id, content: 'Sure, you can visit this weekend.' },
    ],
  });

  // ── GharGullak: a sample savings goal toward a property ──
  const targetDate = new Date();
  targetDate.setFullYear(targetDate.getFullYear() + 2);
  const goal = await prisma.savingsGoal.create({
    data: {
      userId: users[0].id,
      title: 'Down payment — Bandra apartment',
      propertyId: createdProperties[0].id,
      targetAmount: Math.round(Number(createdProperties[0].price) * 0.2),
      savedAmount: 250000,
      targetDate,
      autoSaveAmount: 15000,
      autoSaveFrequency: 'MONTHLY',
      roundUpEnabled: true,
      interestRate: 5,
    },
  });
  await prisma.savingsTransaction.createMany({
    data: [
      { goalId: goal.id, amount: 100000, type: 'DEPOSIT', note: 'Opening deposit' },
      { goalId: goal.id, amount: 15000, type: 'DEPOSIT', note: 'Auto-save' },
      { goalId: goal.id, amount: 15000, type: 'DEPOSIT', note: 'Auto-save' },
      { goalId: goal.id, amount: 120000, type: 'DEPOSIT', note: 'Bonus saved' },
    ],
  });

  console.log('✅ Seed complete!');
  console.log('────────────────────────────────────────');
  console.log('Login credentials (password: Password123):');
  console.log(`  ADMIN  → admin@estatehub.app  / +911000000001`);
  console.log(`  AGENT  → agent1@estatehub.app / +919100000001`);
  console.log(`  USER   → user1@estatehub.app  / +919200000001`);
  console.log('────────────────────────────────────────');
}

main()
  .catch((e) => {
    console.error('❌ Seed failed:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
