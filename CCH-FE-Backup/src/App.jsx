import { useEffect, useState } from 'react'
import {
  Activity,
  Bot,
  Database,
  RefreshCw,
  Server,
  Sparkles,
} from 'lucide-react'
import './App.css'

const monitoredServices = [
  {
    id: 'cch-be',
    name: 'CCH-BE',
    role: 'Backend API',
    endpoint: '/api/backend/healthz',
    icon: Server,
    tone: 'coral',
  },
  {
    id: 'cch-ai-engine',
    name: 'CCH-AI-ENGINE',
    role: 'AI service',
    endpoint: '/api/ai/healthz',
    icon: Bot,
    tone: 'teal',
  },
]

function createInitialStatuses(status) {
  return Object.fromEntries(
    monitoredServices.map((service) => [
      service.id,
      { status, latency: null },
    ]),
  )
}

async function refreshHealth(setStatuses, setCheckedAt, setIsRefreshing) {
  setIsRefreshing(true)
  setStatuses(createInitialStatuses('checking'))

  const results = await Promise.all(
    monitoredServices.map(async (service) => {
      const startedAt = performance.now()

      try {
        const response = await fetch(service.endpoint, {
          signal: AbortSignal.timeout(5000),
        })
        const payload = await response.json()

        if (
          !response.ok ||
          payload.service !== service.id ||
          payload.status !== 'ok'
        ) {
          throw new Error('Health check returned an unexpected response')
        }

        return [service.id, {
          status: 'online',
          latency: Math.round(performance.now() - startedAt),
        }]
      } catch {
        return [service.id, { status: 'offline', latency: null }]
      }
    }),
  )

  setStatuses(Object.fromEntries(results))
  setCheckedAt(new Date())
  setIsRefreshing(false)
}

function ServiceCard({ service, state, index }) {
  const ServiceIcon = service.icon
  const statusLabel = {
    checking: 'Memeriksa',
    online: 'Online',
    offline: 'Offline',
  }[state.status]

  return (
    <article
      className={`service-card service-card--${service.tone}`}
      style={{ animationDelay: `${index * 90}ms` }}
    >
      <div className="service-card__topline">
        <span className="service-icon"><ServiceIcon size={19} strokeWidth={1.8} /></span>
        <span className={`status status--${state.status}`} aria-live="polite">
          <span className="status__dot" />
          {statusLabel}
        </span>
      </div>
      <div className="service-card__title-row">
        <div>
          <h3>{service.name}</h3>
          <p className="service-role">{service.role}</p>
        </div>
        {state.latency !== null && <span className="latency">{state.latency} ms</span>}
      </div>
      <div className="service-card__endpoint">
        <span>GET</span>
        <code>/healthz</code>
      </div>
    </article>
  )
}

function App() {
  const [statuses, setStatuses] = useState(() => createInitialStatuses('checking'))
  const [checkedAt, setCheckedAt] = useState(null)
  const [isRefreshing, setIsRefreshing] = useState(false)
  const onlineCount = Object.values(statuses).filter(
    (service) => service.status === 'online',
  ).length

  useEffect(() => {
    void refreshHealth(setStatuses, setCheckedAt, setIsRefreshing)
  }, [])

  function handleRefresh() {
    void refreshHealth(setStatuses, setCheckedAt, setIsRefreshing)
  }

  return (
    <div className="app-shell">
      <header className="topbar">
        <a className="brand" href="#overview" aria-label="CCH overview">
          <span className="brand__mark">C</span>
          <span className="brand__name">CCH <span>PLATFORM</span></span>
        </a>
        <div className="environment"><span />Local development</div>
      </header>

      <main id="overview" className="main-content">
        <section className="intro-row">
          <div>
            <div className="eyebrow"><Activity size={15} /> SYSTEM STATUS</div>
            <h1>Service overview</h1>
            <p className="intro-copy">CCH modular platform <span className="intro-divider">/</span> Development</p>
          </div>
          <button
            className="refresh-button"
            type="button"
            onClick={handleRefresh}
            disabled={isRefreshing}
            aria-label="Refresh service status"
            title="Refresh service status"
          >
            <RefreshCw size={16} className={isRefreshing ? 'spin' : ''} />
            <span>{isRefreshing ? 'Checking' : 'Refresh status'}</span>
          </button>
        </section>

        <section className="summary-strip" aria-label="Status summary">
          <div className="summary-strip__signal"><span className="signal-bars"><i /><i /><i /></span></div>
          <div className="summary-strip__copy">
            <strong>{onlineCount} <span>/ {monitoredServices.length}</span></strong>
            <span>services online</span>
          </div>
          <div className="summary-strip__divider" />
          <div className="summary-strip__updated">
            <span className="summary-label">Last checked</span>
            <strong>{checkedAt ? checkedAt.toLocaleTimeString('id-ID') : 'Checking now'}</strong>
          </div>
          <Sparkles className="summary-strip__spark" size={20} strokeWidth={1.7} />
        </section>

        <section className="services-section" aria-labelledby="services-heading">
          <div className="section-heading">
            <div>
              <span className="section-kicker">RUNTIME</span>
              <h2 id="services-heading">Application services</h2>
            </div>
            <span className="section-count">0{monitoredServices.length} monitored</span>
          </div>
          <div className="service-grid">
            {monitoredServices.map((service, index) => (
              <ServiceCard
                key={service.id}
                service={service}
                state={statuses[service.id]}
                index={index}
              />
            ))}
            <article className="service-card service-card--database">
              <div className="service-card__topline">
                <span className="service-icon"><Database size={19} strokeWidth={1.8} /></span>
                <span className="status status--planned"><span className="status__dot" />Not connected</span>
              </div>
              <div className="service-card__title-row">
                <div>
                  <h3>MySQL</h3>
                  <p className="service-role">Persistence layer</p>
                </div>
              </div>
              <div className="service-card__endpoint service-card__endpoint--muted">
                Connection not configured
              </div>
            </article>
          </div>
        </section>

        <footer className="page-footer">
          <span>Customer Care Handling</span>
          <span className="footer-mark">FOUNDATION <b>01</b></span>
        </footer>
      </main>
    </div>
  )
}

export default App
