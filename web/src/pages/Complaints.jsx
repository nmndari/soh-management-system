import { useEffect, useState } from 'react'
import {
  Search,
  MessageSquare,
  Wrench,
  Inbox,
  Loader,
  CheckCircle,
  Eye,
  X,
  Send,
  Building2,
  Phone,
  CalendarDays,
  ImageIcon,
} from 'lucide-react'
import './Complaints.css'
import { errorText } from '../services/api'
import {
  COMPLAINT_STATUS,
  getComplaint,
  getComplaintStats,
  listComplaints,
  replyToComplaint,
  updateComplaintStatus,
} from '../services/complaints'
import { useDebounced } from '../utils/date'

const formatDateTime = (iso) => {
  if (!iso) return '-'
  const d = new Date(iso)
  const pad = (n) => String(n).padStart(2, '0')
  return `${d.getFullYear()}.${pad(d.getMonth() + 1)}.${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}`
}

const statusClass = (code) =>
  ({ new: 'new', in_progress: 'progress', resolved: 'resolved', rejected: 'rejected' })[code] || ''

function Complaints() {
  const [complaints, setComplaints] = useState([])
  const [stats, setStats] = useState({ total: 0, new: 0, inProgress: 0, resolved: 0, rejected: 0 })
  const [reloadToken, setReloadToken] = useState(0)
  const [loadedKey, setLoadedKey] = useState(null)

  const [search, setSearch] = useState('')
  const [typeFilter, setTypeFilter] = useState('Бүх төрөл')
  const [statusFilter, setStatusFilter] = useState('Бүх төлөв')
  const debouncedSearch = useDebounced(search)

  const [selected, setSelected] = useState(null)
  const [reply, setReply] = useState('')
  const [saving, setSaving] = useState(false)

  const requestKey = `${debouncedSearch}|${typeFilter}|${statusFilter}|${reloadToken}`
  const loading = loadedKey !== requestKey
  const reload = () => setReloadToken((token) => token + 1)

  // Шүүлтүүрийг сервер гүйцэтгэнэ
  useEffect(() => {
    let cancelled = false

    Promise.all([
      listComplaints({ search: debouncedSearch, type: typeFilter, status: statusFilter }),
      getComplaintStats(),
    ])
      .then(([list, summary]) => {
        if (cancelled) return
        setComplaints(list.items)
        setStats(summary)
      })
      .catch((err) => {
        if (!cancelled) window.alert(errorText(err))
      })
      .finally(() => {
        if (!cancelled) setLoadedKey(requestKey)
      })

    return () => {
      cancelled = true
    }
  }, [debouncedSearch, typeFilter, statusFilter, requestKey])

  const openDetails = async (complaint) => {
    setReply('')
    try {
      setSelected(await getComplaint(complaint.id))
    } catch (err) {
      window.alert(errorText(err))
    }
  }

  const changeStatus = async (statusCode) => {
    if (!selected || selected.statusCode === statusCode) return
    setSaving(true)
    try {
      setSelected(await updateComplaintStatus(selected.id, statusCode))
      reload()
    } catch (err) {
      window.alert(errorText(err))
    } finally {
      setSaving(false)
    }
  }

  const sendReply = async (event) => {
    event.preventDefault()
    if (!reply.trim()) return
    setSaving(true)
    try {
      setSelected(await replyToComplaint(selected.id, reply.trim()))
      setReply('')
      reload()
    } catch (err) {
      window.alert(errorText(err))
    } finally {
      setSaving(false)
    }
  }

  return (
    <div className="complaints-page">
      <div className="complaints-heading">
        <div>
          <span className="complaints-eyebrow">ОРШИН СУУГЧДЫН ХҮСЭЛТ</span>
          <h1>Санал гомдол</h1>
          <p>Оршин суугчдаас апп-аар ирсэн санал гомдол, засварын хүсэлтийг шийдвэрлэх.</p>
        </div>
      </div>

      <div className="complaint-stats">
        <div className="complaint-stat-card">
          <div className="complaint-stat-icon blue"><Inbox size={21} /></div>
          <div><p>Нийт</p><h2>{stats.total}</h2></div>
        </div>
        <div className="complaint-stat-card">
          <div className="complaint-stat-icon orange"><MessageSquare size={21} /></div>
          <div><p>Шинэ</p><h2>{stats.new}</h2></div>
        </div>
        <div className="complaint-stat-card">
          <div className="complaint-stat-icon purple"><Loader size={21} /></div>
          <div><p>Шийдвэрлэж байна</p><h2>{stats.inProgress}</h2></div>
        </div>
        <div className="complaint-stat-card">
          <div className="complaint-stat-icon green"><CheckCircle size={21} /></div>
          <div><p>Шийдвэрлэсэн</p><h2>{stats.resolved}</h2></div>
        </div>
      </div>

      <section className="complaint-table-card">
        <div className="complaint-table-heading">
          <div>
            <h3>Хүсэлтийн жагсаалт</h3>
            <p>Шинэ нь эхэндээ</p>
          </div>
          <span className="complaint-count">
            {loading ? 'Ачаалж байна...' : `${complaints.length} хүсэлт`}
          </span>
        </div>

        <div className="complaint-filters">
          <div className="complaint-search">
            <Search size={18} />
            <input
              placeholder="Гарчиг, агуулга, оршин суугчийн нэрээр хайх..."
              value={search}
              onChange={(event) => setSearch(event.target.value)}
            />
          </div>

          <select value={typeFilter} onChange={(event) => setTypeFilter(event.target.value)}>
            <option>Бүх төрөл</option>
            <option>Санал гомдол</option>
            <option>Засварын хүсэлт</option>
          </select>

          <select value={statusFilter} onChange={(event) => setStatusFilter(event.target.value)}>
            <option>Бүх төлөв</option>
            {Object.values(COMPLAINT_STATUS).map((label) => (
              <option key={label}>{label}</option>
            ))}
          </select>
        </div>

        <div className="complaint-table-wrapper">
          <table className="complaint-table">
            <thead>
              <tr>
                <th>ХҮСЭЛТ</th>
                <th>ОРШИН СУУГЧ</th>
                <th>ТӨРӨЛ</th>
                <th>ОГНОО</th>
                <th>ТӨЛӨВ</th>
                <th>ҮЙЛДЭЛ</th>
              </tr>
            </thead>

            <tbody>
              {complaints.length > 0 ? (
                complaints.map((item) => (
                  <tr key={item.id}>
                    <td>
                      <div className="complaint-name">
                        <div className="complaint-row-icon">
                          {item.typeCode === 'maintenance' ? <Wrench size={17} /> : <MessageSquare size={17} />}
                        </div>
                        <div>
                          <strong>{item.title}</strong>
                          <span>
                            {item.category || 'Ангилалгүй'}
                            {item.replyCount > 0 && ` · ${item.replyCount} хариу`}
                            {item.imageUrls.length > 0 && ` · ${item.imageUrls.length} зураг`}
                          </span>
                        </div>
                      </div>
                    </td>

                    <td>
                      <div className="complaint-resident">
                        <strong>{item.resident.name}</strong>
                        <span>{item.resident.entrance}-р орц · {item.resident.apartment} тоот</span>
                      </div>
                    </td>

                    <td><span className="complaint-type">{item.type}</span></td>

                    <td className="complaint-date-cell">{formatDateTime(item.createdAt)}</td>

                    <td>
                      <span className={`complaint-status ${statusClass(item.statusCode)}`}>
                        {item.status}
                      </span>
                    </td>

                    <td>
                      <div className="complaint-actions">
                        <button type="button" title="Дэлгэрэнгүй, хариу бичих" onClick={() => openDetails(item)}>
                          <Eye size={16} />
                        </button>
                      </div>
                    </td>
                  </tr>
                ))
              ) : (
                <tr>
                  <td colSpan="6" className="complaint-empty">
                    <Inbox size={30} />
                    <strong>{loading ? 'Ачаалж байна...' : 'Хүсэлт олдсонгүй'}</strong>
                    {!loading && <span>Оршин суугчид апп-аар илгээсэн хүсэлт энд харагдана.</span>}
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </section>

      {selected && (
        <div className="complaint-modal-overlay" onClick={() => setSelected(null)}>
          <div className="complaint-modal complaint-details-modal" onClick={(event) => event.stopPropagation()}>
            <div className="complaint-modal-heading">
              <div>
                <span>{selected.type.toUpperCase()}</span>
                <h2>{selected.title}</h2>
                <p>{selected.category || 'Ангилалгүй'}</p>
              </div>
              <button type="button" onClick={() => setSelected(null)} aria-label="Хаах">
                <X size={20} />
              </button>
            </div>

            <div className="complaint-detail-grid">
              <div>
                <Building2 size={17} />
                <span>Оршин суугч</span>
                <strong>{selected.resident.name}</strong>
              </div>
              <div>
                <Building2 size={17} />
                <span>Байршил</span>
                <strong>{selected.resident.entrance}-р орц · {selected.resident.apartment} тоот</strong>
              </div>
              <div>
                <Phone size={17} />
                <span>Утас</span>
                <strong>{selected.resident.phone}</strong>
              </div>
              <div>
                <CalendarDays size={17} />
                <span>Илгээсэн</span>
                <strong>{formatDateTime(selected.createdAt)}</strong>
              </div>
            </div>

            <div className="complaint-detail-description">
              <h3>Агуулга</h3>
              <p>{selected.content}</p>
            </div>

            {selected.imageUrls.length > 0 && (
              <div className="complaint-images">
                <h3><ImageIcon size={15} /> Зураг</h3>
                <div>
                  {selected.imageUrls.map((url) => (
                    <a key={url} href={url} target="_blank" rel="noreferrer">
                      <img src={url} alt="Хавсаргасан зураг" />
                    </a>
                  ))}
                </div>
              </div>
            )}

            <div className="complaint-form-field">
              <label htmlFor="complaint-status">Төлөв</label>
              <select
                id="complaint-status"
                value={selected.statusCode}
                disabled={saving}
                onChange={(event) => changeStatus(event.target.value)}
              >
                {Object.entries(COMPLAINT_STATUS).map(([code, label]) => (
                  <option key={code} value={code}>{label}</option>
                ))}
              </select>
              <small className="complaint-hint">Төлөв солигдоход оршин суугчид мэдэгдэл очно.</small>
            </div>

            <div className="complaint-thread">
              <h3>Харилцаа ({selected.replies.length})</h3>
              {selected.replies.length === 0 && (
                <p className="complaint-thread-empty">Хариу бичээгүй байна.</p>
              )}
              {selected.replies.map((item) => (
                <div
                  key={item.id}
                  className={`complaint-message ${item.authorType === 'admin' ? 'from-admin' : 'from-resident'}`}
                >
                  <p>{item.message}</p>
                  <small>{item.authorName} · {formatDateTime(item.createdAt)}</small>
                </div>
              ))}
            </div>

            <form className="complaint-reply" onSubmit={sendReply}>
              <label htmlFor="complaint-reply" className="visually-hidden">Хариу</label>
              <textarea
                id="complaint-reply"
                rows="3"
                maxLength={2000}
                placeholder="Оршин суугчид хариу бичих..."
                value={reply}
                onChange={(event) => setReply(event.target.value)}
              />
              <button type="submit" className="complaint-publish-btn" disabled={saving || !reply.trim()}>
                <Send size={16} />
                {saving ? 'Илгээж байна...' : 'Хариу илгээх'}
              </button>
            </form>
          </div>
        </div>
      )}
    </div>
  )
}

export default Complaints
