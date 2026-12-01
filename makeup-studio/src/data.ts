export type LessonFormat = 'in-studio' | 'online'
export type Instrument =
  | 'Piano'
  | 'Guitar'
  | 'Voice'
  | 'Violin'
  | 'Drums'
  | 'Bass'
  | 'Ukulele'

export type FamilyMember = {
  id: string
  name: string
  role: 'parent' | 'student'
  instruments: Instrument[]
  avatarHue: number
}

export type MakeupPass = {
  id: string
  instrument: Instrument
  ownerId: string
  expiresOn: string
  status: 'available' | 'booked' | 'expired'
}

export type Teacher = {
  id: string
  name: string
  instruments: Instrument[]
  locations: string[]
  formats: LessonFormat[]
  bio: string
  years: number
}

export type Slot = {
  id: string
  teacherId: string
  location: string
  format: LessonFormat
  instrument: Instrument
  startsAt: string
  minutes: number
}

export type Booking = {
  id: string
  slotId: string
  passId: string
  studentId: string
  teacherId: string
  reminder: 'email' | 'sms' | 'both' | 'none'
  createdAt: string
}

export const LOCATIONS = [
  'Royal Oak Studio',
  'Birmingham Studio',
  'Online Classroom',
] as const

export const INSTRUMENTS: Instrument[] = [
  'Piano',
  'Guitar',
  'Voice',
  'Violin',
  'Drums',
  'Bass',
  'Ukulele',
]

export const FAMILY: FamilyMember[] = [
  {
    id: 'm-lincoln',
    name: 'Lincoln',
    role: 'parent',
    instruments: [],
    avatarHue: 160,
  },
  {
    id: 'm-maya',
    name: 'Maya Chen',
    role: 'student',
    instruments: ['Piano', 'Voice'],
    avatarHue: 28,
  },
  {
    id: 'm-jordan',
    name: 'Jordan Chen',
    role: 'student',
    instruments: ['Guitar', 'Ukulele'],
    avatarHue: 200,
  },
]

export const TEACHERS: Teacher[] = [
  {
    id: 't-aria',
    name: 'Aria Patel',
    instruments: ['Piano', 'Voice'],
    locations: ['Royal Oak Studio', 'Online Classroom'],
    formats: ['in-studio', 'online'],
    bio: 'Classical & contemporary piano with warm guided practice sessions.',
    years: 12,
  },
  {
    id: 't-marcus',
    name: 'Marcus Lee',
    instruments: ['Guitar', 'Bass', 'Ukulele'],
    locations: ['Birmingham Studio', 'Online Classroom'],
    formats: ['in-studio', 'online'],
    bio: 'Songwriting-forward lessons that keep make-ups feeling productive.',
    years: 9,
  },
  {
    id: 't-sofia',
    name: 'Sofia Ramirez',
    instruments: ['Violin', 'Piano'],
    locations: ['Royal Oak Studio', 'Birmingham Studio'],
    formats: ['in-studio'],
    bio: 'Technique-focused studio sessions — great when you need a different coach.',
    years: 15,
  },
  {
    id: 't-devon',
    name: 'Devon Brooks',
    instruments: ['Drums', 'Bass'],
    locations: ['Birmingham Studio', 'Online Classroom'],
    formats: ['in-studio', 'online'],
    bio: 'Groove, timing, and confidence for in-studio or remote make-ups.',
    years: 8,
  },
]

function isoDaysFromNow(days: number, hour: number, minute = 0): string {
  const d = new Date()
  d.setDate(d.getDate() + days)
  d.setHours(hour, minute, 0, 0)
  return d.toISOString()
}

export const INITIAL_PASSES: MakeupPass[] = [
  {
    id: 'p-1',
    instrument: 'Piano',
    ownerId: 'm-maya',
    expiresOn: isoDaysFromNow(45, 12),
    status: 'available',
  },
  {
    id: 'p-2',
    instrument: 'Piano',
    ownerId: 'm-maya',
    expiresOn: isoDaysFromNow(60, 12),
    status: 'available',
  },
  {
    id: 'p-3',
    instrument: 'Guitar',
    ownerId: 'm-jordan',
    expiresOn: isoDaysFromNow(30, 12),
    status: 'available',
  },
  {
    id: 'p-4',
    instrument: 'Voice',
    ownerId: 'm-maya',
    expiresOn: isoDaysFromNow(20, 12),
    status: 'available',
  },
]

export const INITIAL_SLOTS: Slot[] = [
  {
    id: 's-1',
    teacherId: 't-aria',
    location: 'Royal Oak Studio',
    format: 'in-studio',
    instrument: 'Piano',
    startsAt: isoDaysFromNow(2, 16, 0),
    minutes: 30,
  },
  {
    id: 's-2',
    teacherId: 't-aria',
    location: 'Online Classroom',
    format: 'online',
    instrument: 'Piano',
    startsAt: isoDaysFromNow(2, 17, 30),
    minutes: 30,
  },
  {
    id: 's-3',
    teacherId: 't-aria',
    location: 'Online Classroom',
    format: 'online',
    instrument: 'Voice',
    startsAt: isoDaysFromNow(3, 15, 0),
    minutes: 30,
  },
  {
    id: 's-4',
    teacherId: 't-marcus',
    location: 'Birmingham Studio',
    format: 'in-studio',
    instrument: 'Guitar',
    startsAt: isoDaysFromNow(1, 18, 0),
    minutes: 30,
  },
  {
    id: 's-5',
    teacherId: 't-marcus',
    location: 'Online Classroom',
    format: 'online',
    instrument: 'Ukulele',
    startsAt: isoDaysFromNow(4, 16, 30),
    minutes: 30,
  },
  {
    id: 's-6',
    teacherId: 't-sofia',
    location: 'Royal Oak Studio',
    format: 'in-studio',
    instrument: 'Piano',
    startsAt: isoDaysFromNow(5, 14, 0),
    minutes: 45,
  },
  {
    id: 's-7',
    teacherId: 't-sofia',
    location: 'Birmingham Studio',
    format: 'in-studio',
    instrument: 'Violin',
    startsAt: isoDaysFromNow(3, 11, 0),
    minutes: 30,
  },
  {
    id: 's-8',
    teacherId: 't-devon',
    location: 'Birmingham Studio',
    format: 'in-studio',
    instrument: 'Drums',
    startsAt: isoDaysFromNow(2, 19, 0),
    minutes: 30,
  },
  {
    id: 's-9',
    teacherId: 't-devon',
    location: 'Online Classroom',
    format: 'online',
    instrument: 'Bass',
    startsAt: isoDaysFromNow(6, 17, 0),
    minutes: 30,
  },
  {
    id: 's-10',
    teacherId: 't-marcus',
    location: 'Birmingham Studio',
    format: 'in-studio',
    instrument: 'Bass',
    startsAt: isoDaysFromNow(7, 15, 30),
    minutes: 30,
  },
  {
    id: 's-11',
    teacherId: 't-aria',
    location: 'Royal Oak Studio',
    format: 'in-studio',
    instrument: 'Voice',
    startsAt: isoDaysFromNow(8, 13, 0),
    minutes: 30,
  },
  {
    id: 's-12',
    teacherId: 't-sofia',
    location: 'Royal Oak Studio',
    format: 'in-studio',
    instrument: 'Violin',
    startsAt: isoDaysFromNow(4, 10, 30),
    minutes: 45,
  },
]

export const HOW_IT_WORKS = [
  {
    title: 'Log in once',
    body: 'Open your family portal and see every make-up pass in one place — no flyer QR hunt required.',
  },
  {
    title: 'Book any open studio slot',
    body: 'Pick any location, any available teacher, and choose online or in-studio for each make-up.',
  },
  {
    title: 'Different teacher = guided practice',
    body: 'A make-up with another instructor is still valuable coaching — treated as a guided practice session.',
  },
  {
    title: 'Swap instruments yourself',
    body: 'Need piano instead of voice? Convert a pass in-app. No front-desk request needed for this demo.',
  },
  {
    title: 'Share across the family',
    body: 'Assign an unused pass to another student on the account so the credit never sits unused.',
  },
  {
    title: 'Get a reminder',
    body: 'Choose email, text, or both when you book — so make-ups actually get attended.',
  },
] as const

export function formatSlotTime(iso: string): string {
  return new Intl.DateTimeFormat('en-US', {
    weekday: 'short',
    month: 'short',
    day: 'numeric',
    hour: 'numeric',
    minute: '2-digit',
    timeZone: 'America/Detroit',
  }).format(new Date(iso))
}

export function formatExpiry(iso: string): string {
  return new Intl.DateTimeFormat('en-US', {
    month: 'short',
    day: 'numeric',
    year: 'numeric',
    timeZone: 'America/Detroit',
  }).format(new Date(iso))
}

export function teacherById(id: string): Teacher | undefined {
  return TEACHERS.find((t) => t.id === id)
}

export function memberById(id: string): FamilyMember | undefined {
  return FAMILY.find((m) => m.id === id)
}
