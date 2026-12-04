import { useEffect, useMemo, useState } from 'react'
import {
  Plus,
  Search,
  ClipboardList,
  CalendarClock,
  CheckCircle,
  FileText,
  Eye,
  Pencil,
  Trash2,
  X,
  Bell,
  Clock,
  Users,
  BarChart3,
  CircleHelp,
  ListChecks,
  Send,
  Lock,
} from 'lucide-react'
import './Voting.css'
import { errorText } from '../services/api'
import {
  closePoll,
  createPoll,
  deletePoll,
  getPollResults,
  isTextType,
  listPolls,
  publishPoll,
  unpublishPoll,
  updatePoll,
} from '../services/polls'
import { todayString } from '../utils/date'

const addDays = (days) => {
  const date = new Date()
  date.setDate(date.getDate() + days)
  return todayString(date)
}

const makeEmptyQuestion = () => ({
  key: `${Date.now()}-${Math.random()}`,
  title: '',
  type: 'Нэг сонголт',
  required: true,
  options: ['Тийм', 'Үгүй'],
})

const emptyForm = () => ({
  title: '',
  description: '',
  audience: 'Бүх оршин суугч',
  startDate: todayString(),
  startTime: '09:00',
  endDate: addDays(7),
  endTime: '18:00',
  allowAnonymous: false,
  oneResponse: true,
  notify: false,
  questions: [makeEmptyQuestion()],
})

const formatDate = (date) => {
  if (!date) return '-'
  const [year, month, day] = date.split('-')
  return `${year}.${month}.${day}`
}

// Серверийн төлөв (draft | active | closed) болон хугацаанаас харагдах төлвийг тооцно
const getSurveyStatus = (survey) => {
  if (survey.status === 'draft') return 'Ноорог'
  if (survey.status === 'closed') return 'Дууссан'

  const now = new Date()
  if (survey.startsAt && now < new Date(survey.startsAt)) return 'Эхлэхийг хүлээж буй'
  if (survey.endsAt && now > new Date(survey.endsAt)) return 'Дууссан'
  return 'Идэвхтэй'
}

const statusClass = (status) => {
  if (status === 'Идэвхтэй') return 'active'
  if (status === 'Дууссан') return 'completed'
  if (status === 'Эхлэхийг хүлээж буй') return 'waiting'
  return 'draft'
}

function Voting() {
  const [surveys, setSurveys] = useState([])
  const [reloadToken, setReloadToken] = useState(0)
  const [loadedToken, setLoadedToken] = useState(null)
  const [search, setSearch] = useState('')
  const [statusFilter, setStatusFilter] = useState('Бүх төлөв')
  const [showModal, setShowModal] = useState(false)
  const [saving, setSaving] = useState(false)
  const [selectedSurvey, setSelectedSurvey] = useState(null)
  const [viewSurvey, setViewSurvey] = useState(null)
  const [results, setResults] = useState(null)
  const [form, setForm] = useState(emptyForm)

  const loading = loadedToken !== reloadToken
  const reload = () => setReloadToken((token) => token + 1)

  // Санал асуулгуудыг серверээс авна (цөөн тул шүүлтүүрийг вебэд хийнэ)
  useEffect(() => {
    let cancelled = false
    listPolls()
      .then((items) => {
        if (!cancelled) setSurveys(items)
      })
      .catch((err) => {
        if (!cancelled) window.alert(errorText(err))
      })
      .finally(() => {
        if (!cancelled) setLoadedToken(reloadToken)
      })
    return () => {
      cancelled = true
    }
  }, [reloadToken])

  const surveysWithStatus = useMemo(
    () => surveys.map((survey) => ({ ...survey, currentStatus: getSurveyStatus(survey) })),
    [surveys]
  )

  const activeCount = surveysWithStatus.filter((survey) => survey.currentStatus === 'Идэвхтэй').length
  const completedCount = surveysWithStatus.filter((survey) => survey.currentStatus === 'Дууссан').length
  const draftCount = surveysWithStatus.filter((survey) => survey.currentStatus === 'Ноорог').length

  const filteredSurveys = surveysWithStatus.filter((survey) => {
    const matchesSearch = survey.title.toLowerCase().includes(search.toLowerCase())
    const matchesStatus = statusFilter === 'Бүх төлөв' || survey.currentStatus === statusFilter
    return matchesSearch && matchesStatus
  })

  // Үйлдэл хийгээд жагсаалтыг дахин ачаална
  const run = async (action) => {
    try {
      await action()
      reload()
      return true
    } catch (err) {
      window.alert(errorText(err))
      return false
    }
  }

  const openCreateModal = () => {
    setSelectedSurvey(null)
    setForm(emptyForm())
    setShowModal(true)
  }

  const openEditModal = (survey) => {
    setSelectedSurvey(survey)
    setForm({
      ...emptyForm(),
      ...survey,
      questions: survey.questions.length
        ? survey.questions.map((question) => ({
            ...question,
            key: String(question.id),
            options: question.options.length ? [...question.options] : ['Тийм', 'Үгүй'],
          }))
        : [makeEmptyQuestion()],
    })
    setShowModal(true)
  }

  const closeModal = () => {
    setShowModal(false)
    setSelectedSurvey(null)
    setForm(emptyForm())
  }

  const updateQuestion = (questionKey, changes) => {
    setForm((prev) => ({
      ...prev,
      questions: prev.questions.map((question) =>
        question.key === questionKey ? { ...question, ...changes } : question
      ),
    }))
  }

  const addQuestion = () => {
    setForm((prev) => ({
      ...prev,
      questions: [...prev.questions, makeEmptyQuestion()],
    }))
  }

  const removeQuestion = (questionKey) => {
    setForm((prev) => ({
      ...prev,
      questions: prev.questions.filter((question) => question.key !== questionKey),
    }))
  }

  const updateOption = (questionKey, optionIndex, value) => {
    setForm((prev) => ({
      ...prev,
      questions: prev.questions.map((question) =>
        question.key === questionKey
          ? {
              ...question,
              options: question.options.map((option, index) =>
                index === optionIndex ? value : option
              ),
            }
          : question
      ),
    }))
  }

  const addOption = (questionKey) => {
    setForm((prev) => ({
      ...prev,
      questions: prev.questions.map((question) =>
        question.key === questionKey
          ? { ...question, options: [...question.options, ''] }
          : question
      ),
    }))
  }

  const removeOption = (questionKey, optionIndex) => {
    setForm((prev) => ({
      ...prev,
      questions: prev.questions.map((question) =>
        question.key === questionKey
          ? {
              ...question,
              options: question.options.filter((_, index) => index !== optionIndex),
            }
          : question
      ),
    }))
  }

  const handleSubmit = async (event) => {
    event.preventDefault()

    const action = event.nativeEvent.submitter?.value === 'publish' ? 'publish' : 'draft'

    if (!form.title.trim()) {
      window.alert('Санал асуулгын нэрийг оруулна уу.')
      return
    }

    if (form.questions.some((question) => !question.title.trim())) {
      window.alert('Бүх асуултын текстийг оруулна уу.')
      return
    }

    if (
      form.questions.some(
        (question) =>
          !isTextType(question.type) &&
          question.options.map((option) => option.trim()).filter(Boolean).length < 2
      )
    ) {
      window.alert('Сонголтот асуулт бүр дор хаяж 2 хариултын сонголттой байх ёстой.')
      return
    }

    const start = new Date(`${form.startDate}T${form.startTime}:00`)
    const end = new Date(`${form.endDate}T${form.endTime}:00`)

    if (end <= start) {
      window.alert('Дуусах хугацаа эхлэх хугацаанаас хойш байх ёстой.')
      return
    }

    setSaving(true)
    const saved = await run(() =>
      selectedSurvey
        ? updatePoll(selectedSurvey.id, form, action)
        : createPoll(form, action)
    )
    setSaving(false)

    if (saved) closeModal()
  }

  const handleDelete = async (id) => {
    if (!window.confirm('Энэ санал асуулгыг устгахдаа итгэлтэй байна уу?')) return
    if ((await run(() => deletePoll(id))) && viewSurvey?.id === id) setViewSurvey(null)
  }

  const handlePublish = (id) => run(() => publishPoll(id))

  const handleUnpublish = (id) => run(() => unpublishPoll(id))

  const handleClose = (id) => {
    if (!window.confirm('Санал асуулгыг хааж, хариулт авахыг зогсоох уу?')) return
    run(() => closePoll(id))
  }

  const openResults = async (survey) => {
    try {
      setResults(await getPollResults(survey.id))
    } catch (err) {
      window.alert(errorText(err))
    }
  }

  return (
    <div className="voting-page">
      <div className="voting-heading">
        <div>
          <span className="voting-eyebrow">ОРШИН СУУГЧДЫН ОРОЛЦОО</span>
          <h1>Санал асуулга</h1>
          <p>Оршин суугчдаас санал, хүсэлт болон үнэлгээ авах.</p>
        </div>
        <button className="add-survey-btn" onClick={openCreateModal}>
          <Plus size={18} />
          Шинэ санал асуулга
        </button>
      </div>

      <div className="voting-stats">
        <div className="voting-stat-card">
          <div className="voting-stat-icon blue"><ClipboardList size={21} /></div>
          <div><p>Нийт санал асуулга</p><h2>{surveys.length}</h2></div>
        </div>
        <div className="voting-stat-card">
          <div className="voting-stat-icon green"><CheckCircle size={21} /></div>
          <div><p>Идэвхтэй</p><h2>{activeCount}</h2></div>
        </div>
        <div className="voting-stat-card">
          <div className="voting-stat-icon purple"><BarChart3 size={21} /></div>
          <div><p>Дууссан</p><h2>{completedCount}</h2></div>
        </div>
        <div className="voting-stat-card">
          <div className="voting-stat-icon orange"><FileText size={21} /></div>
          <div><p>Ноорог</p><h2>{draftCount}</h2></div>
        </div>
      </div>

      <section className="voting-table-card">
        <div className="voting-table-heading">
          <div>
            <h3>Санал асуулгын жагсаалт</h3>
            <p>Үүсгэсэн болон нийтэлсэн санал асуулгууд</p>
          </div>
          <span className="voting-count">
            {loading ? 'Ачаалж байна...' : `${filteredSurveys.length} санал асуулга`}
          </span>
        </div>

        <div className="voting-filters">
          <div className="voting-search">
            <Search size={18} />
            <input
              placeholder="Санал асуулгын нэрээр хайх..."
              value={search}
              onChange={(event) => setSearch(event.target.value)}
            />
          </div>
          <select value={statusFilter} onChange={(event) => setStatusFilter(event.target.value)}>
            <option>Бүх төлөв</option>
            <option>Ноорог</option>
            <option>Эхлэхийг хүлээж буй</option>
            <option>Идэвхтэй</option>
            <option>Дууссан</option>
          </select>
        </div>

        <div className="voting-table-wrapper">
          <table className="voting-table">
            <thead>
              <tr>
                <th>САНАЛ АСУУЛГЫН МЭДЭЭЛЭЛ</th>
                <th>ХАМРАХ ХҮРЭЭ</th>
                <th>ХУГАЦАА</th>
                <th>ХАРИУЛТ</th>
                <th>ТӨЛӨВ</th>
                <th>ҮЙЛДЭЛ</th>
              </tr>
            </thead>
            <tbody>
              {filteredSurveys.length ? (
                filteredSurveys.map((survey) => (
                  <tr key={survey.id}>
                    <td>
                      <div className="survey-name">
                        <div className="survey-row-icon"><ClipboardList size={17} /></div>
                        <div>
                          <strong>{survey.title}</strong>
                          <span>{survey.questions.length} асуулт</span>
                        </div>
                      </div>
                    </td>
                    <td><span className="survey-audience">{survey.audience}</span></td>
                    <td>
                      <div className="survey-date">
                        <strong>{formatDate(survey.startDate)} – {formatDate(survey.endDate)}</strong>
                        <span><Clock size={12} /> {survey.startTime || '-'} – {survey.endTime || '-'}</span>
                      </div>
                    </td>
                    <td><span className="survey-responses"><Users size={14} /> {survey.responses}</span></td>
                    <td>
                      <span className={`survey-status ${statusClass(survey.currentStatus)}`}>
                        {survey.currentStatus}
                      </span>
                    </td>
                    <td>
                      <div className="survey-actions">
                        <button type="button" title="Харах" onClick={() => setViewSurvey(survey)}><Eye size={16} /></button>
                        <button type="button" title="Үр дүн" onClick={() => openResults(survey)}><BarChart3 size={16} /></button>

                        {/* Хариулт авч эхэлсэн асуулгыг засвал үр дүн гажих тул зөвхөн ноорог засна */}
                        {survey.status === 'draft' && (
                          <>
                            <button type="button" title="Засах" onClick={() => openEditModal(survey)}><Pencil size={16} /></button>
                            <button type="button" title="Нийтлэх" className="publish-action" onClick={() => handlePublish(survey.id)}><Send size={15} /></button>
                          </>
                        )}
                        {survey.status === 'active' && survey.responses === 0 && (
                          <button type="button" title="Ноорог болгох (засах)" onClick={() => handleUnpublish(survey.id)}><FileText size={15} /></button>
                        )}
                        {survey.status === 'active' && (
                          <button type="button" title="Хаах" onClick={() => handleClose(survey.id)}><Lock size={15} /></button>
                        )}
                        {survey.responses === 0 && (
                          <button type="button" title="Устгах" className="delete-action" onClick={() => handleDelete(survey.id)}><Trash2 size={16} /></button>
                        )}
                      </div>
                    </td>
                  </tr>
                ))
              ) : (
                <tr>
                  <td colSpan="6" className="voting-empty">
                    <ClipboardList size={30} />
                    <strong>{loading ? 'Ачаалж байна...' : 'Санал асуулга олдсонгүй'}</strong>
                    {!loading && <span>Хайлтын нөхцөлөө өөрчлөөд үзнэ үү.</span>}
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>
      </section>

      {showModal && (
        <div className="voting-modal-overlay" onClick={closeModal}>
          <div className="voting-modal" onClick={(event) => event.stopPropagation()}>
            <div className="voting-modal-heading">
              <div>
                <span>САНАЛ АСУУЛГЫН УДИРДЛАГА</span>
                <h2>{selectedSurvey ? 'Санал асуулга засах' : 'Шинэ санал асуулга үүсгэх'}</h2>
                <p>Асуултуудаа үүсгэж, санал авах хугацааг тохируулна уу.</p>
              </div>
              <button type="button" onClick={closeModal}><X size={20} /></button>
            </div>

            <form onSubmit={handleSubmit}>
              <div className="voting-form-field">
                <label htmlFor="survey-title">Санал асуулгын нэр *</label>
                <input
                  id="survey-title"
                  required
                  maxLength={200}
                  placeholder="Жишээ: Лифт шинэчлэх эсэх санал"
                  value={form.title}
                  onChange={(event) => setForm({ ...form, title: event.target.value })}
                />
              </div>

              <div className="voting-form-field">
                <label htmlFor="survey-description">Тайлбар</label>
                <textarea
                  id="survey-description"
                  rows="2"
                  maxLength={2000}
                  placeholder="Санал асуулгын зорилго, нэмэлт мэдээлэл..."
                  value={form.description}
                  onChange={(event) => setForm({ ...form, description: event.target.value })}
                />
              </div>

              <div className="voting-form-field">
                <label htmlFor="survey-audience">Хүлээн авагч *</label>
                <select
                  id="survey-audience"
                  value={form.audience}
                  onChange={(event) => setForm({ ...form, audience: event.target.value })}
                >
                  <option>Бүх оршин суугч</option>
                  <option>1-р орц</option>
                  <option>2-р орц</option>
                  <option>3-р орц</option>
                </select>
              </div>

              <div className="voting-section-heading">
                <div><ListChecks size={17} /><strong>Асуултууд</strong></div>
                <button type="button" onClick={addQuestion}><Plus size={15} /> Асуулт нэмэх</button>
              </div>

              {form.questions.map((question, index) => (
                <div className="voting-question-card" key={question.key}>
                  <div className="voting-question-top">
                    <strong>Асуулт {index + 1}</strong>
                    {form.questions.length > 1 && (
                      <button type="button" title="Асуулт устгах" onClick={() => removeQuestion(question.key)}>
                        <Trash2 size={15} />
                      </button>
                    )}
                  </div>

                  <div className="voting-form-field">
                    <label>Асуултын текст *</label>
                    <input
                      required
                      maxLength={500}
                      placeholder="Асуултаа бичнэ үү..."
                      value={question.title}
                      onChange={(event) => updateQuestion(question.key, { title: event.target.value })}
                    />
                  </div>

                  <div className="voting-form-row">
                    <div className="voting-form-field">
                      <label>Хариултын төрөл</label>
                      <select
                        value={question.type}
                        onChange={(event) => {
                          const type = event.target.value
                          updateQuestion(question.key, {
                            type,
                            options: isTextType(type)
                              ? []
                              : question.options?.length >= 2 ? question.options : ['Тийм', 'Үгүй'],
                          })
                        }}
                      >
                        <option>Нэг сонголт</option>
                        <option>Олон сонголт</option>
                        <option>Богино хариулт</option>
                        <option>Урт хариулт</option>
                      </select>
                    </div>

                    <label className="voting-required-toggle">
                      <input
                        type="checkbox"
                        checked={question.required}
                        onChange={(event) => updateQuestion(question.key, { required: event.target.checked })}
                      />
                      Заавал хариулах
                    </label>
                  </div>

                  {!isTextType(question.type) && (
                    <div className="voting-options">
                      <label>Хариултын сонголтууд</label>
                      {question.options.map((option, optionIndex) => (
                        <div className="voting-option-row" key={optionIndex}>
                          <span className={question.type === 'Нэг сонголт' ? 'option-radio' : 'option-checkbox'} />
                          <input
                            required
                            maxLength={300}
                            value={option}
                            placeholder={`Сонголт ${optionIndex + 1}`}
                            onChange={(event) => updateOption(question.key, optionIndex, event.target.value)}
                          />
                          {question.options.length > 2 && (
                            <button type="button" onClick={() => removeOption(question.key, optionIndex)} title="Сонголт устгах">
                              <X size={14} />
                            </button>
                          )}
                        </div>
                      ))}
                      {question.options.length < 10 && (
                        <button type="button" className="add-option-btn" onClick={() => addOption(question.key)}>
                          <Plus size={14} /> Сонголт нэмэх
                        </button>
                      )}
                    </div>
                  )}
                </div>
              ))}

              <div className="voting-section-heading">
                <div><CalendarClock size={17} /><strong>Хугацааны тохиргоо</strong></div>
              </div>

              <div className="voting-date-grid">
                <div className="voting-form-field">
                  <label htmlFor="survey-start-date">Эхлэх огноо *</label>
                  <input
                    id="survey-start-date"
                    type="date"
                    required
                    value={form.startDate}
                    onChange={(event) => setForm({ ...form, startDate: event.target.value })}
                  />
                </div>
                <div className="voting-form-field">
                  <label htmlFor="survey-start-time">Эхлэх цаг *</label>
                  <input
                    id="survey-start-time"
                    type="time"
                    required
                    value={form.startTime}
                    onChange={(event) => setForm({ ...form, startTime: event.target.value })}
                  />
                </div>
                <div className="voting-form-field">
                  <label htmlFor="survey-end-date">Дуусах огноо *</label>
                  <input
                    id="survey-end-date"
                    type="date"
                    required
                    min={form.startDate}
                    value={form.endDate}
                    onChange={(event) => setForm({ ...form, endDate: event.target.value })}
                  />
                </div>
                <div className="voting-form-field">
                  <label htmlFor="survey-end-time">Дуусах цаг *</label>
                  <input
                    id="survey-end-time"
                    type="time"
                    required
                    value={form.endTime}
                    onChange={(event) => setForm({ ...form, endTime: event.target.value })}
                  />
                </div>
              </div>

              <div className="voting-settings">
                <label className="voting-setting">
                  <input
                    type="checkbox"
                    checked={form.oneResponse}
                    onChange={(event) => setForm({ ...form, oneResponse: event.target.checked })}
                  />
                  <span>
                    <strong>Нэг оршин суугч нэг удаа хариулах</strong>
                    <small>Давхар хариулт өгөхөөс сэргийлнэ.</small>
                  </span>
                </label>

                <label className="voting-setting">
                  <input
                    type="checkbox"
                    checked={form.allowAnonymous}
                    onChange={(event) => setForm({ ...form, allowAnonymous: event.target.checked })}
                  />
                  <span>
                    <strong>Нэргүй санал авах</strong>
                    <small>Текст хариултын хажууд оршин суугчийн нэрийг харуулахгүй.</small>
                  </span>
                </label>

                <label className="voting-setting">
                  <input
                    type="checkbox"
                    checked={form.notify}
                    onChange={(event) => setForm({ ...form, notify: event.target.checked })}
                  />
                  <span>
                    <strong>Мэдэгдэл илгээх</strong>
                    <small>Нийтлэх үед сонгосон оршин суугчдын апп руу мэдэгдэл очно.</small>
                  </span>
                </label>
              </div>

              <div className="voting-modal-actions">
                <button type="button" className="voting-cancel-btn" onClick={closeModal}>Болих</button>
                <button type="submit" value="draft" className="voting-draft-btn" disabled={saving}>
                  <FileText size={16} /> Ноорог хадгалах
                </button>
                <button type="submit" value="publish" className="voting-publish-btn" disabled={saving}>
                  <Send size={16} /> {saving ? 'Хадгалж байна...' : 'Нийтлэх'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {viewSurvey && (
        <div className="voting-modal-overlay" onClick={() => setViewSurvey(null)}>
          <div className="voting-modal voting-details-modal" onClick={(event) => event.stopPropagation()}>
            <div className="voting-modal-heading">
              <div>
                <span>САНАЛ АСУУЛГЫН ДЭЛГЭРЭНГҮЙ</span>
                <h2>{viewSurvey.title}</h2>
              </div>
              <button type="button" onClick={() => setViewSurvey(null)}><X size={20} /></button>
            </div>

            <div className="voting-detail-meta">
              <span className={`survey-status ${statusClass(getSurveyStatus(viewSurvey))}`}>
                {getSurveyStatus(viewSurvey)}
              </span>
              <span><Users size={14} /> {viewSurvey.audience}</span>
              <span><ClipboardList size={14} /> {viewSurvey.questions.length} асуулт</span>
            </div>

            <div className="voting-detail-grid">
              <div>
                <CalendarClock size={17} />
                <span>Эхлэх</span>
                <strong>{formatDate(viewSurvey.startDate)} {viewSurvey.startTime}</strong>
              </div>
              <div>
                <Clock size={17} />
                <span>Дуусах</span>
                <strong>{formatDate(viewSurvey.endDate)} {viewSurvey.endTime}</strong>
              </div>
              <div>
                <Users size={17} />
                <span>Нийт хариулт</span>
                <strong>{viewSurvey.responses}</strong>
              </div>
              <div>
                <Bell size={17} />
                <span>Мэдэгдэл</span>
                <strong>{viewSurvey.notify ? 'Идэвхтэй' : 'Идэвхгүй'}</strong>
              </div>
            </div>

            {viewSurvey.description && (
              <p className="voting-detail-description">{viewSurvey.description}</p>
            )}

            <div className="voting-detail-questions">
              <h3><CircleHelp size={17} /> Асуултууд</h3>
              {viewSurvey.questions.map((question, index) => (
                <div className="voting-preview-question" key={question.id}>
                  <strong>{index + 1}. {question.title}</strong>
                  <span>
                    {question.type}
                    {question.required ? ' · Заавал' : ' · Сонголттой'}
                  </span>

                  {question.options.map((option, optionIndex) => (
                    <p key={optionIndex}>○ {option}</p>
                  ))}

                  {isTextType(question.type) && (
                    <div className="voting-answer-placeholder">
                      {question.type === 'Урт хариулт'
                        ? 'Дэлгэрэнгүй хариулт...'
                        : 'Хариултаа бичнэ үү...'}
                    </div>
                  )}
                </div>
              ))}
            </div>

            <button
              type="button"
              className="voting-close-details"
              onClick={() => setViewSurvey(null)}
            >
              Хаах
            </button>
          </div>
        </div>
      )}

      {results && (
        <div className="voting-modal-overlay" onClick={() => setResults(null)}>
          <div className="voting-modal voting-details-modal" onClick={(event) => event.stopPropagation()}>
            <div className="voting-modal-heading">
              <div>
                <span>САНАЛ АСУУЛГЫН ҮР ДҮН</span>
                <h2>{results.title}</h2>
              </div>
              <button type="button" onClick={() => setResults(null)}><X size={20} /></button>
            </div>

            <div className="voting-detail-grid">
              <div>
                <Users size={17} />
                <span>Хариулсан</span>
                <strong>{results.responseCount}</strong>
              </div>
              <div>
                <Users size={17} />
                <span>Хамрагдах</span>
                <strong>{results.eligible}</strong>
              </div>
              <div>
                <BarChart3 size={17} />
                <span>Оролцоо</span>
                <strong>{results.turnout}%</strong>
              </div>
              <div>
                <Lock size={17} />
                <span>Нэргүй</span>
                <strong>{results.allowAnonymous ? 'Тийм' : 'Үгүй'}</strong>
              </div>
            </div>

            <div className="voting-detail-questions">
              {results.questions.map((question, index) => (
                <div className="voting-preview-question" key={question.id}>
                  <strong>{index + 1}. {question.title}</strong>
                  <span>{question.typeLabel} · {question.answered} хүн хариулсан</span>

                  {question.options.map((option) => (
                    <div className="voting-result-row" key={option.id}>
                      <div className="voting-result-label">
                        <span>{option.text}</span>
                        <strong>{option.votes} ({option.percent}%)</strong>
                      </div>
                      <div className="voting-result-bar">
                        <div style={{ width: `${option.percent}%` }} />
                      </div>
                    </div>
                  ))}

                  {question.textAnswers && (
                    question.textAnswers.length ? (
                      <ul className="voting-text-answers">
                        {question.textAnswers.map((answer, answerIndex) => (
                          <li key={answerIndex}>
                            <p>{answer.text}</p>
                            <small>{answer.author || 'Нэргүй'}</small>
                          </li>
                        ))}
                      </ul>
                    ) : (
                      <div className="voting-answer-placeholder">Хариулт алга</div>
                    )
                  )}
                </div>
              ))}
            </div>

            <button type="button" className="voting-close-details" onClick={() => setResults(null)}>
              Хаах
            </button>
          </div>
        </div>
      )}
    </div>
  )
}

export default Voting
