import { useEffect, useMemo, useState } from 'react'
import './App.css'
import {
  FAMILY,
  HOW_IT_WORKS,
  INITIAL_PASSES,
  INITIAL_SLOTS,
  INSTRUMENTS,
  LOCATIONS,
  TEACHERS,
  formatExpiry,
  formatSlotTime,
  memberById,
  teacherById,
  type Booking,
  type Instrument,
  type LessonFormat,
  type MakeupPass,
  type Slot,
} from './data'

type View = 'landing' | 'home' | 'book' | 'passes' | 'guide'

type Toast = { id: number; message: string }

const REGULAR_TEACHER: Record<string, string> = {
  'm-maya': 't-aria',
  'm-jordan': 't-marcus',
}

function Avatar({ name, hue, size = 40 }: { name: string; hue: number; size?: number }) {
  const initials = name
    .split(' ')
    .map((p) => p[0])
    .join('')
    .slice(0, 2)
  return (
    <span
      className="avatar"
      style={{
        width: size,
        height: size,
        background: `linear-gradient(145deg, hsl(${hue} 42% 42%), hsl(${hue + 24} 35% 28%))`,
      }}
      aria-hidden
    >
      {initials}
    </span>
  )
}

function NoteIcon() {
  return (
    <svg className="note-icon" viewBox="0 0 40 40" aria-hidden>
      <path
        d="M8 28c0-1.5 1-3 3-3h2v-12l16-3v14c0 1.5-1 3-3 3h-1"
        fill="none"
        stroke="currentColor"
        strokeWidth="2.2"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
      <circle cx="11" cy="29" r="3.2" fill="currentColor" />
      <circle cx="25" cy="26" r="3.2" fill="currentColor" />
    </svg>
  )
}

export default function App() {
  const [view, setView] = useState<View>('landing')
  const [passes, setPasses] = useState<MakeupPass[]>(INITIAL_PASSES)
  const [slots, setSlots] = useState<Slot[]>(INITIAL_SLOTS)
  const [bookings, setBookings] = useState<Booking[]>([])
  const [toasts, setToasts] = useState<Toast[]>([])
  const [entered, setEntered] = useState(false)

  const [studentId, setStudentId] = useState('m-maya')
  const [instrument, setInstrument] = useState<Instrument | 'all'>('all')
  const [location, setLocation] = useState<string>('all')
  const [format, setFormat] = useState<LessonFormat | 'all'>('all')
  const [teacherId, setTeacherId] = useState<string>('all')
  const [selectedSlotId, setSelectedSlotId] = useState<string | null>(null)
  const [reminder, setReminder] = useState<Booking['reminder']>('both')

  const [convertPassId, setConvertPassId] = useState<string>('')
  const [convertTo, setConvertTo] = useState<Instrument>('Guitar')
  const [assignPassId, setAssignPassId] = useState<string>('')
  const [assignTo, setAssignTo] = useState('m-jordan')

  const availablePasses = useMemo(
    () => passes.filter((p) => p.status === 'available'),
    [passes],
  )

  const openSlotCount = useMemo(
    () => slots.filter((s) => !bookings.some((b) => b.slotId === s.id)).length,
    [slots, bookings],
  )

  const filteredSlots = useMemo(() => {
    return slots
      .filter((s) => !bookings.some((b) => b.slotId === s.id))
      .filter((s) => instrument === 'all' || s.instrument === instrument)
      .filter((s) => location === 'all' || s.location === location)
      .filter((s) => format === 'all' || s.format === format)
      .filter((s) => teacherId === 'all' || s.teacherId === teacherId)
      .sort((a, b) => +new Date(a.startsAt) - +new Date(b.startsAt))
  }, [slots, bookings, instrument, location, format, teacherId])

  const selectedSlot = slots.find((s) => s.id === selectedSlotId) ?? null
  const matchingPass = selectedSlot
    ? availablePasses.find(
        (p) => p.instrument === selectedSlot.instrument && p.ownerId === studentId,
      ) ??
      availablePasses.find((p) => p.instrument === selectedSlot.instrument)
    : null

  function pushToast(message: string) {
    const id = Date.now() + Math.random()
    setToasts((t) => [...t, { id, message }])
    window.setTimeout(() => {
      setToasts((t) => t.filter((x) => x.id !== id))
    }, 3200)
  }

  function enterPortal() {
    setEntered(true)
    setView('home')
  }

  function confirmBooking() {
    if (!selectedSlot || !matchingPass) {
      pushToast('Pick a slot that matches an available pass.')
      return
    }
    const booking: Booking = {
      id: `b-${Date.now()}`,
      slotId: selectedSlot.id,
      passId: matchingPass.id,
      studentId,
      teacherId: selectedSlot.teacherId,
      reminder,
      createdAt: new Date().toISOString(),
    }
    setBookings((b) => [booking, ...b])
    setPasses((ps) =>
      ps.map((p) => (p.id === matchingPass.id ? { ...p, status: 'booked' as const } : p)),
    )
    setSlots((ss) => ss.filter((s) => s.id !== selectedSlot.id))
    setSelectedSlotId(null)
    pushToast(
      reminder === 'none'
        ? 'Make-up booked. Reminder skipped.'
        : `Make-up booked. ${reminder === 'both' ? 'Email + text' : reminder} reminder set.`,
    )
    setView('home')
  }

  function convertPass() {
    const pass = availablePasses.find((p) => p.id === convertPassId)
    if (!pass) {
      pushToast('Choose a pass to convert.')
      return
    }
    if (pass.instrument === convertTo) {
      pushToast('Already that instrument.')
      return
    }
    setPasses((ps) =>
      ps.map((p) => (p.id === pass.id ? { ...p, instrument: convertTo } : p)),
    )
    pushToast(`Pass converted: ${pass.instrument} → ${convertTo}`)
  }

  function assignPass() {
    const pass = availablePasses.find((p) => p.id === assignPassId)
    if (!pass) {
      pushToast('Choose a pass to share.')
      return
    }
    if (pass.ownerId === assignTo) {
      pushToast('That student already holds this pass.')
      return
    }
    setPasses((ps) =>
      ps.map((p) => (p.id === pass.id ? { ...p, ownerId: assignTo } : p)),
    )
    const to = memberById(assignTo)?.name ?? 'family member'
    pushToast(`Pass assigned to ${to}`)
  }

  useEffect(() => {
    if (view === 'landing') setEntered(false)
  }, [view])

  const isGuidedPractice =
    selectedSlot && REGULAR_TEACHER[studentId]
      ? selectedSlot.teacherId !== REGULAR_TEACHER[studentId]
      : false

  return (
    <div className={`app ${entered || view !== 'landing' ? 'app-in' : ''}`}>
      <div className="staff-bg" aria-hidden />

      {view !== 'landing' && (
        <header className="topbar">
          <button className="brand-lockup" onClick={() => setView('home')} type="button">
            <span className="brand-mark" aria-hidden>
              <NoteIcon />
            </span>
            <span>
              <span className="brand-name">Expressions</span>
              <span className="brand-sub">Music Academy</span>
            </span>
          </button>
          <nav className="nav" aria-label="Primary">
            <button
              type="button"
              className={view === 'home' ? 'active' : ''}
              onClick={() => setView('home')}
            >
              Home
            </button>
            <button
              type="button"
              className={view === 'book' ? 'active' : ''}
              onClick={() => setView('book')}
            >
              Book
            </button>
            <button
              type="button"
              className={view === 'passes' ? 'active' : ''}
              onClick={() => setView('passes')}
            >
              Passes
            </button>
            <button
              type="button"
              className={view === 'guide' ? 'active' : ''}
              onClick={() => setView('guide')}
            >
              How it works
            </button>
          </nav>
          <div className="sample-pill" title="Demo uses sample family data">
            Sample data
          </div>
        </header>
      )}

      {view === 'landing' && (
        <section className="hero">
          <div className="hero-copy">
            <p className="eyebrow">Family portal · improved demo</p>
            <h1>
              <span className="hero-brand">Expressions</span>
              <span className="hero-title">Make-up lessons, without the front-desk runaround.</span>
            </h1>
            <p className="hero-lede">
              See every pass, book any open teacher or studio, swap instruments yourself, and share
              credits across your family — all in one calm place.
            </p>
            <div className="hero-cta">
              <button type="button" className="btn primary" onClick={enterPortal}>
                Enter family portal
              </button>
              <button type="button" className="btn ghost" onClick={() => { setEntered(true); setView('guide') }}>
                See how it works
              </button>
            </div>
          </div>
          <div className="hero-stage" aria-hidden>
            <div className="hero-glow" />
            <div className="hero-panel">
              <div className="hero-panel-top">
                <span>Make-up passes</span>
                <strong>{availablePasses.length} ready</strong>
              </div>
              <ul className="hero-pass-list">
                {availablePasses.slice(0, 3).map((p) => (
                  <li key={p.id}>
                    <NoteIcon />
                    <div>
                      <strong>{p.instrument}</strong>
                      <span>{memberById(p.ownerId)?.name}</span>
                    </div>
                  </li>
                ))}
              </ul>
              <div className="hero-wave" />
            </div>
          </div>
        </section>
      )}

      {view === 'home' && (
        <main className="page fade-in">
          <section className="page-intro">
            <div>
              <p className="eyebrow">Chen family account</p>
              <h2>Ready when practice gets interrupted.</h2>
              <p className="lede">
                You have <strong>{availablePasses.length}</strong> make-up{' '}
                {availablePasses.length === 1 ? 'pass' : 'passes'} left. Book any studio, any
                available teacher — online or in person.
              </p>
            </div>
            <button type="button" className="btn primary" onClick={() => setView('book')}>
              Book a make-up
            </button>
          </section>

          <section className="stats-row" aria-label="Pass summary">
            <div className="stat">
              <span>Available</span>
              <strong>{availablePasses.length}</strong>
            </div>
            <div className="stat">
              <span>Booked this demo</span>
              <strong>{bookings.length}</strong>
            </div>
            <div className="stat">
              <span>Open slots</span>
              <strong>{openSlotCount}</strong>
            </div>
          </section>

          <section className="split">
            <div className="panel">
              <div className="panel-head">
                <h3>Family</h3>
                <span>Passes travel with the account</span>
              </div>
              <ul className="family-list">
                {FAMILY.filter((m) => m.role === 'student').map((m) => {
                  const count = availablePasses.filter((p) => p.ownerId === m.id).length
                  return (
                    <li key={m.id}>
                      <Avatar name={m.name} hue={m.avatarHue} />
                      <div>
                        <strong>{m.name}</strong>
                        <span>{m.instruments.join(' · ')}</span>
                      </div>
                      <em>
                        {count} pass{count === 1 ? '' : 'es'}
                      </em>
                    </li>
                  )
                })}
              </ul>
            </div>

            <div className="panel">
              <div className="panel-head">
                <h3>Your passes</h3>
                <button type="button" className="text-link" onClick={() => setView('passes')}>
                  Manage
                </button>
              </div>
              <ul className="pass-list">
                {availablePasses.map((p) => (
                  <li key={p.id}>
                    <div className="pass-chip">{p.instrument}</div>
                    <div>
                      <strong>{memberById(p.ownerId)?.name}</strong>
                      <span>Expires {formatExpiry(p.expiresOn)}</span>
                    </div>
                  </li>
                ))}
                {availablePasses.length === 0 && (
                  <li className="empty">No unused passes — nice work catching up.</li>
                )}
              </ul>
            </div>
          </section>

          {bookings.length > 0 && (
            <section className="panel upcoming">
              <div className="panel-head">
                <h3>Upcoming make-ups</h3>
              </div>
              <ul className="booking-list">
                {bookings.map((b) => {
                  const slot = INITIAL_SLOTS.find((s) => s.id === b.slotId)
                  const teacher = teacherById(b.teacherId)
                  const student = memberById(b.studentId)
                  if (!slot) return null
                  return (
                    <li key={b.id}>
                      <div>
                        <strong>
                          {slot.instrument} with {teacher?.name}
                        </strong>
                        <span>
                          {student?.name} · {formatSlotTime(slot.startsAt)} · {slot.location}
                        </span>
                      </div>
                      <span className={`tag ${slot.format}`}>
                        {slot.format === 'online' ? 'Online' : 'In-studio'}
                      </span>
                    </li>
                  )
                })}
              </ul>
            </section>
          )}

          <section className="improvements">
            <h3>What this demo improves</h3>
            <div className="improve-grid">
              <article>
                <strong>Self-serve instrument swap</strong>
                <p>No asking the front desk — convert a pass in the Passes tab.</p>
              </article>
              <article>
                <strong>Live filtered availability</strong>
                <p>Teacher, studio, instrument, and online/in-studio in one booking view.</p>
              </article>
              <article>
                <strong>Family sharing + reminders</strong>
                <p>Reassign unused credits and choose email/SMS when you confirm.</p>
              </article>
            </div>
          </section>
        </main>
      )}

      {view === 'book' && (
        <main className="page fade-in">
          <section className="page-intro compact">
            <div>
              <p className="eyebrow">Book a make-up</p>
              <h2>Find an open seat.</h2>
              <p className="lede">
                Filter by who teaches, where you want to be, and whether you need online or
                in-studio.
              </p>
            </div>
          </section>

          <section className="filters" aria-label="Availability filters">
            <label>
              Student
              <select value={studentId} onChange={(e) => setStudentId(e.target.value)}>
                {FAMILY.filter((m) => m.role === 'student').map((m) => (
                  <option key={m.id} value={m.id}>
                    {m.name}
                  </option>
                ))}
              </select>
            </label>
            <label>
              Instrument
              <select
                value={instrument}
                onChange={(e) => setInstrument(e.target.value as Instrument | 'all')}
              >
                <option value="all">Any</option>
                {INSTRUMENTS.map((i) => (
                  <option key={i} value={i}>
                    {i}
                  </option>
                ))}
              </select>
            </label>
            <label>
              Location
              <select value={location} onChange={(e) => setLocation(e.target.value)}>
                <option value="all">Any studio</option>
                {LOCATIONS.map((l) => (
                  <option key={l} value={l}>
                    {l}
                  </option>
                ))}
              </select>
            </label>
            <label>
              Format
              <select
                value={format}
                onChange={(e) => setFormat(e.target.value as LessonFormat | 'all')}
              >
                <option value="all">Online or in-studio</option>
                <option value="in-studio">In-studio</option>
                <option value="online">Online</option>
              </select>
            </label>
            <label>
              Teacher
              <select value={teacherId} onChange={(e) => setTeacherId(e.target.value)}>
                <option value="all">Any teacher</option>
                {TEACHERS.map((t) => (
                  <option key={t.id} value={t.id}>
                    {t.name}
                  </option>
                ))}
              </select>
            </label>
          </section>

          <section className="book-layout">
            <div className="slot-column">
              {filteredSlots.length === 0 && (
                <div className="empty-panel">No open slots match those filters.</div>
              )}
              {filteredSlots.map((slot) => {
                const teacher = teacherById(slot.teacherId)!
                const selected = selectedSlotId === slot.id
                const hasPass = availablePasses.some((p) => p.instrument === slot.instrument)
                return (
                  <button
                    key={slot.id}
                    type="button"
                    className={`slot ${selected ? 'selected' : ''} ${hasPass ? '' : 'dim'}`}
                    onClick={() => setSelectedSlotId(slot.id)}
                  >
                    <div className="slot-top">
                      <strong>{formatSlotTime(slot.startsAt)}</strong>
                      <span className={`tag ${slot.format}`}>
                        {slot.format === 'online' ? 'Online' : 'In-studio'}
                      </span>
                    </div>
                    <div className="slot-body">
                      <Avatar name={teacher.name} hue={40 + teacher.years * 8} size={36} />
                      <div>
                        <strong>
                          {slot.instrument} · {teacher.name}
                        </strong>
                        <span>
                          {slot.location} · {slot.minutes} min
                        </span>
                      </div>
                    </div>
                    {!hasPass && <em className="need-pass">Needs a {slot.instrument} pass</em>}
                  </button>
                )
              })}
            </div>

            <aside className="confirm-panel">
              <h3>Confirm booking</h3>
              {!selectedSlot && <p className="muted">Select a time on the left.</p>}
              {selectedSlot && (
                <>
                  <dl className="details">
                    <div>
                      <dt>When</dt>
                      <dd>{formatSlotTime(selectedSlot.startsAt)}</dd>
                    </div>
                    <div>
                      <dt>Teacher</dt>
                      <dd>{teacherById(selectedSlot.teacherId)?.name}</dd>
                    </div>
                    <div>
                      <dt>Where</dt>
                      <dd>
                        {selectedSlot.location} ·{' '}
                        {selectedSlot.format === 'online' ? 'Online' : 'In-studio'}
                      </dd>
                    </div>
                    <div>
                      <dt>Student</dt>
                      <dd>{memberById(studentId)?.name}</dd>
                    </div>
                    <div>
                      <dt>Pass</dt>
                      <dd>
                        {matchingPass
                          ? `${matchingPass.instrument} (${memberById(matchingPass.ownerId)?.name})`
                          : 'No matching pass'}
                      </dd>
                    </div>
                  </dl>

                  {isGuidedPractice && (
                    <p className="callout">
                      Different teacher than usual — this make-up counts as a{' '}
                      <strong>guided practice session</strong>.
                    </p>
                  )}

                  <label className="stack-label">
                    Reminder
                    <select
                      value={reminder}
                      onChange={(e) => setReminder(e.target.value as Booking['reminder'])}
                    >
                      <option value="both">Email + text</option>
                      <option value="email">Email only</option>
                      <option value="sms">Text only</option>
                      <option value="none">No reminder</option>
                    </select>
                  </label>

                  <button
                    type="button"
                    className="btn primary wide"
                    disabled={!matchingPass}
                    onClick={confirmBooking}
                  >
                    Use 1 pass & book
                  </button>
                </>
              )}

              <div className="teacher-strip">
                <h4>Teachers</h4>
                {TEACHERS.map((t) => (
                  <div key={t.id} className="teacher-mini">
                    <Avatar name={t.name} hue={40 + t.years * 8} size={32} />
                    <div>
                      <strong>{t.name}</strong>
                      <span>{t.instruments.join(', ')}</span>
                    </div>
                  </div>
                ))}
              </div>
            </aside>
          </section>
        </main>
      )}

      {view === 'passes' && (
        <main className="page fade-in">
          <section className="page-intro compact">
            <div>
              <p className="eyebrow">Pass management</p>
              <h2>Convert or share without the desk.</h2>
              <p className="lede">
                The flyer said “ask the front desk” to change instruments. This demo lets families
                do it themselves — and move unused passes between siblings.
              </p>
            </div>
          </section>

          <section className="manage-grid">
            <div className="panel">
              <div className="panel-head">
                <h3>Convert instrument</h3>
              </div>
              <label className="stack-label">
                Pass
                <select
                  value={convertPassId}
                  onChange={(e) => {
                    setConvertPassId(e.target.value)
                    const p = availablePasses.find((x) => x.id === e.target.value)
                    if (p) {
                      const next = INSTRUMENTS.find((i) => i !== p.instrument) ?? p.instrument
                      setConvertTo(next)
                    }
                  }}
                >
                  <option value="">Choose a pass…</option>
                  {availablePasses.map((p) => (
                    <option key={p.id} value={p.id}>
                      {p.instrument} · {memberById(p.ownerId)?.name} · exp{' '}
                      {formatExpiry(p.expiresOn)}
                    </option>
                  ))}
                </select>
              </label>
              <label className="stack-label">
                New instrument
                <select
                  value={convertTo}
                  onChange={(e) => setConvertTo(e.target.value as Instrument)}
                >
                  {INSTRUMENTS.map((i) => (
                    <option key={i} value={i}>
                      {i}
                    </option>
                  ))}
                </select>
              </label>
              <button type="button" className="btn primary" onClick={convertPass}>
                Convert pass
              </button>
            </div>

            <div className="panel">
              <div className="panel-head">
                <h3>Share with family</h3>
              </div>
              <label className="stack-label">
                Pass
                <select value={assignPassId} onChange={(e) => setAssignPassId(e.target.value)}>
                  <option value="">Choose a pass…</option>
                  {availablePasses.map((p) => (
                    <option key={p.id} value={p.id}>
                      {p.instrument} · currently {memberById(p.ownerId)?.name}
                    </option>
                  ))}
                </select>
              </label>
              <label className="stack-label">
                Assign to
                <select value={assignTo} onChange={(e) => setAssignTo(e.target.value)}>
                  {FAMILY.filter((m) => m.role === 'student').map((m) => (
                    <option key={m.id} value={m.id}>
                      {m.name}
                    </option>
                  ))}
                </select>
              </label>
              <button type="button" className="btn primary" onClick={assignPass}>
                Assign pass
              </button>
            </div>
          </section>

          <section className="panel">
            <div className="panel-head">
              <h3>All available passes</h3>
            </div>
            <ul className="pass-table">
              {availablePasses.map((p) => (
                <li key={p.id}>
                  <span className="pass-chip">{p.instrument}</span>
                  <span>{memberById(p.ownerId)?.name}</span>
                  <span>Expires {formatExpiry(p.expiresOn)}</span>
                  <span className="ok">Ready</span>
                </li>
              ))}
              {availablePasses.length === 0 && (
                <li className="empty">No available passes right now.</li>
              )}
            </ul>
          </section>
        </main>
      )}

      {view === 'guide' && (
        <main className="page fade-in">
          <section className="page-intro compact">
            <div>
              <p className="eyebrow">How it works</p>
              <h2>Booking make-up lessons, clarified.</h2>
              <p className="lede">
                Same rules families already know from the studio flyer — presented as a guided
                flow instead of a wall of bullets and a QR code.
              </p>
            </div>
            <button type="button" className="btn primary" onClick={() => setView('book')}>
              Start booking
            </button>
          </section>

          <ol className="guide-list">
            {HOW_IT_WORKS.map((step, index) => (
              <li key={step.title}>
                <span className="step-num">{index + 1}</span>
                <div>
                  <strong>{step.title}</strong>
                  <p>{step.body}</p>
                </div>
              </li>
            ))}
          </ol>
        </main>
      )}

      <div className="toast-rack" aria-live="polite">
        {toasts.map((t) => (
          <div key={t.id} className="toast">
            {t.message}
          </div>
        ))}
      </div>
    </div>
  )
}
