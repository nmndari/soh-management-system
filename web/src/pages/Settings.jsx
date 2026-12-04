import { useEffect, useState } from 'react'
import { useLocation } from 'react-router-dom'
import {
  Building2,
  Wallet,
  Tags,
  UserRound,
  Save,
  Plus,
  Pencil,
  Trash2,
  Check,
  X,
  KeyRound,
  ReceiptText,
} from 'lucide-react'
import './Settings.css'
import { errorText } from '../services/api'
import { currentAdmin } from '../services/auth'
import {
  CATEGORY_TYPES,
  changePassword,
  createCategory,
  deleteCategory,
  getSettings,
  listAllCategories,
  generateMonthlyCharges,
  renameCategory,
  saveSettings,
} from '../services/settings'
import { currentPeriod, periodLabel, recentPeriods } from '../utils/date'

const emptySettings = {
  name: '',
  address: '',
  phone: '',
  email: '',
  entranceCount: 1,
  monthlyFee: 0,
  feeDueDay: 10,
  bankName: '',
  bankAccount: '',
}

// Ирэх сар болон сүүлийн 3 сар
const chargePeriods = (() => {
  const now = new Date()
  const next = currentPeriod(new Date(now.getFullYear(), now.getMonth() + 1, 1))
  return [next, ...recentPeriods(3)]
})()

const formatMoney = (amount) => `${new Intl.NumberFormat('mn-MN').format(amount || 0)} ₮`

function Settings() {
  const location = useLocation()
  const admin = currentAdmin()

  /* ---------- СӨХ-ийн мэдээлэл ---------- */
  const [settings, setSettings] = useState(emptySettings)
  const [savingSettings, setSavingSettings] = useState(false)
  const [settingsMessage, setSettingsMessage] = useState('')

  /* ---------- Сарын төлбөр ---------- */
  const [chargePeriod, setChargePeriod] = useState(currentPeriod())
  const [chargeMessage, setChargeMessage] = useState('')
  const [generating, setGenerating] = useState(false)

  /* ---------- Ангилал ---------- */
  const [categories, setCategories] = useState([])
  const [categoryType, setCategoryType] = useState('expense')
  const [newCategory, setNewCategory] = useState('')
  const [editing, setEditing] = useState(null) // { id, name }

  /* ---------- Нууц үг ---------- */
  const [passwords, setPasswords] = useState({ current: '', next: '', confirm: '' })
  const [passwordMessage, setPasswordMessage] = useState('')
  const [savingPassword, setSavingPassword] = useState(false)

  useEffect(() => {
    let cancelled = false
    Promise.all([getSettings(), listAllCategories()])
      .then(([soh, list]) => {
        if (cancelled) return
        setSettings({
          ...emptySettings,
          ...Object.fromEntries(Object.entries(soh).map(([key, value]) => [key, value ?? ''])),
        })
        setCategories(list)
      })
      .catch((err) => window.alert(errorText(err)))
    return () => {
      cancelled = true
    }
  }, [])

  // Header-ийн "Хувийн мэдээлэл" цэснээс #profile руу шууд гүйлгэнэ
  useEffect(() => {
    if (location.hash) {
      document.getElementById(location.hash.slice(1))?.scrollIntoView({ behavior: 'smooth' })
    }
  }, [location.hash])

  const handleSaveSettings = async (event) => {
    event.preventDefault()
    setSavingSettings(true)
    setSettingsMessage('')
    try {
      const saved = await saveSettings(settings)
      setSettings({
        ...emptySettings,
        ...Object.fromEntries(Object.entries(saved).map(([key, value]) => [key, value ?? ''])),
      })
      setSettingsMessage('Хадгаллаа.')
    } catch (err) {
      window.alert(errorText(err))
    } finally {
      setSavingSettings(false)
    }
  }

  const handleGenerate = async () => {
    if (!window.confirm(`${periodLabel(chargePeriod)}-ын төлбөрийн нэхэмжлэлийг бүх оршин суугчид үүсгэх үү?`)) {
      return
    }
    setGenerating(true)
    setChargeMessage('')
    try {
      const { created } = await generateMonthlyCharges(chargePeriod)
      setChargeMessage(
        created
          ? `${created} оршин суугчид нэхэмжлэл үүслээ.`
          : 'Бүх оршин суугчид энэ сарын нэхэмжлэл аль хэдийн үүссэн байна.'
      )
    } catch (err) {
      window.alert(errorText(err))
    } finally {
      setGenerating(false)
    }
  }

  const reloadCategories = async () => setCategories(await listAllCategories())

  const handleAddCategory = async (event) => {
    event.preventDefault()
    if (!newCategory.trim()) return
    try {
      await createCategory(categoryType, newCategory.trim())
      setNewCategory('')
      await reloadCategories()
    } catch (err) {
      window.alert(errorText(err))
    }
  }

  const handleRename = async (category) => {
    if (!editing?.name.trim() || editing.name.trim() === category.name) {
      setEditing(null)
      return
    }
    try {
      await renameCategory(category, editing.name.trim())
      setEditing(null)
      await reloadCategories()
    } catch (err) {
      window.alert(errorText(err))
    }
  }

  const handleDeleteCategory = async (category) => {
    if (!window.confirm(`"${category.name}" ангиллыг устгах уу?`)) return
    try {
      await deleteCategory(category)
      await reloadCategories()
    } catch (err) {
      // Ашиглагдаж байгаа ангилал 409 буцаана
      window.alert(err.status === 409 ? 'Энэ ангиллыг ашигласан бүртгэл байгаа тул устгах боломжгүй.' : errorText(err))
    }
  }

  const handleChangePassword = async (event) => {
    event.preventDefault()
    setPasswordMessage('')
    if (passwords.next !== passwords.confirm) {
      setPasswordMessage('Шинэ нууц үг таарахгүй байна.')
      return
    }
    setSavingPassword(true)
    try {
      await changePassword(passwords.current, passwords.next)
      setPasswords({ current: '', next: '', confirm: '' })
      setPasswordMessage('Нууц үг солигдлоо. Бусад төхөөрөмжөөс гарсан.')
    } catch (err) {
      setPasswordMessage(errorText(err))
    } finally {
      setSavingPassword(false)
    }
  }

  const field = (key) => ({
    id: `settings-${key}`,
    value: settings[key],
    onChange: (event) => setSettings({ ...settings, [key]: event.target.value }),
  })

  const visibleCategories = categories.filter((category) => category.type === categoryType)

  return (
    <div className="settings-page">
      <div className="settings-heading">
        <div>
          <span className="settings-eyebrow">СИСТЕМИЙН ТОХИРГОО</span>
          <h1>Тохиргоо</h1>
          <p>СӨХ-ийн мэдээлэл, сарын хураамж, ангилал болон нэвтрэх эрхээ удирдах.</p>
        </div>
      </div>

      <div className="settings-grid">
        {/* СӨХ-ИЙН МЭДЭЭЛЭЛ */}
        <section className="settings-card">
          <div className="settings-card-heading">
            <Building2 size={18} />
            <div>
              <h3>СӨХ-ийн мэдээлэл</h3>
              <p>Оршин суугчдын апп-д харагдана.</p>
            </div>
          </div>

          <form onSubmit={handleSaveSettings}>
            <div className="settings-form-field">
              <label htmlFor="settings-name">СӨХ-ийн нэр *</label>
              <input required maxLength={150} {...field('name')} />
            </div>

            <div className="settings-form-field">
              <label htmlFor="settings-address">Хаяг</label>
              <input maxLength={300} {...field('address')} />
            </div>

            <div className="settings-form-row">
              <div className="settings-form-field">
                <label htmlFor="settings-phone">Утас</label>
                <input maxLength={20} {...field('phone')} />
              </div>
              <div className="settings-form-field">
                <label htmlFor="settings-email">И-мэйл</label>
                <input type="email" maxLength={150} {...field('email')} />
              </div>
            </div>

            <div className="settings-form-row three">
              <div className="settings-form-field">
                <label htmlFor="settings-entranceCount">Орцны тоо *</label>
                <input type="number" min="1" max="50" required {...field('entranceCount')} />
              </div>
              <div className="settings-form-field">
                <label htmlFor="settings-monthlyFee">Сарын хураамж (₮) *</label>
                <input type="number" min="0" step="1000" required {...field('monthlyFee')} />
              </div>
              <div className="settings-form-field">
                <label htmlFor="settings-feeDueDay">Төлөх өдөр *</label>
                <input type="number" min="1" max="28" required {...field('feeDueDay')} />
              </div>
            </div>

            <div className="settings-form-row">
              <div className="settings-form-field">
                <label htmlFor="settings-bankName">Банк</label>
                <input maxLength={100} {...field('bankName')} />
              </div>
              <div className="settings-form-field">
                <label htmlFor="settings-bankAccount">Дансны дугаар</label>
                <input maxLength={50} {...field('bankAccount')} />
              </div>
            </div>

            <div className="settings-actions">
              {settingsMessage && <span className="settings-success">{settingsMessage}</span>}
              <button type="submit" className="settings-publish-btn" disabled={savingSettings}>
                <Save size={16} />
                {savingSettings ? 'Хадгалж байна...' : 'Хадгалах'}
              </button>
            </div>
          </form>
        </section>

        <div className="settings-column">
          {/* САРЫН ТӨЛБӨР */}
          <section className="settings-card">
            <div className="settings-card-heading">
              <Wallet size={18} />
              <div>
                <h3>Сарын төлбөрийн нэхэмжлэл</h3>
                <p>
                  Бүх оршин суугчид {formatMoney(settings.monthlyFee)} нэхэмжлэл үүсгэнэ.
                  Үүсгэсэн нэхэмжлэлээр «Төлсөн / Төлөөгүй» төлөв тооцогдоно.
                </p>
              </div>
            </div>

            <div className="settings-inline">
              <label htmlFor="settings-charge-period" className="visually-hidden">Сар</label>
              <select
                id="settings-charge-period"
                value={chargePeriod}
                onChange={(event) => setChargePeriod(event.target.value)}
              >
                {chargePeriods.map((period) => (
                  <option key={period} value={period}>{periodLabel(period)}</option>
                ))}
              </select>
              <button type="button" className="settings-publish-btn" onClick={handleGenerate} disabled={generating}>
                <ReceiptText size={16} />
                {generating ? 'Үүсгэж байна...' : 'Нэхэмжлэл үүсгэх'}
              </button>
            </div>
            {chargeMessage && <p className="settings-success block">{chargeMessage}</p>}
            <p className="settings-hint">Шинэ оршин суугч бүртгэхэд тухайн сарын нэхэмжлэл автоматаар үүснэ.</p>
          </section>

          {/* АНГИЛАЛ */}
          <section className="settings-card">
            <div className="settings-card-heading">
              <Tags size={18} />
              <div>
                <h3>Ангилал</h3>
                <p>Зардал, орлого, зарлал, санал гомдлын ангилал.</p>
              </div>
            </div>

            <div className="settings-tabs" role="tablist" aria-label="Ангиллын төрөл">
              {Object.entries(CATEGORY_TYPES).map(([type, label]) => (
                <button
                  key={type}
                  type="button"
                  role="tab"
                  aria-selected={categoryType === type}
                  className={categoryType === type ? 'active' : ''}
                  onClick={() => {
                    setCategoryType(type)
                    setEditing(null)
                  }}
                >
                  {label}
                </button>
              ))}
            </div>

            <ul className="settings-category-list">
              {visibleCategories.map((category) => (
                <li key={category.id}>
                  {editing?.id === category.id ? (
                    <>
                      <input
                        aria-label="Ангиллын нэр"
                        value={editing.name}
                        maxLength={100}
                        autoFocus
                        onChange={(event) => setEditing({ ...editing, name: event.target.value })}
                        onKeyDown={(event) => {
                          if (event.key === 'Enter') handleRename(category)
                          if (event.key === 'Escape') setEditing(null)
                        }}
                      />
                      <button type="button" title="Хадгалах" onClick={() => handleRename(category)}><Check size={15} /></button>
                      <button type="button" title="Болих" onClick={() => setEditing(null)}><X size={15} /></button>
                    </>
                  ) : (
                    <>
                      <span>{category.name}</span>
                      <button type="button" title="Нэр солих" onClick={() => setEditing({ id: category.id, name: category.name })}>
                        <Pencil size={14} />
                      </button>
                      <button type="button" title="Устгах" className="delete-action" onClick={() => handleDeleteCategory(category)}>
                        <Trash2 size={14} />
                      </button>
                    </>
                  )}
                </li>
              ))}
              {visibleCategories.length === 0 && <li className="settings-empty">Ангилал алга</li>}
            </ul>

            <form className="settings-inline" onSubmit={handleAddCategory}>
              <label htmlFor="settings-new-category" className="visually-hidden">Шинэ ангилал</label>
              <input
                id="settings-new-category"
                placeholder="Шинэ ангиллын нэр"
                maxLength={100}
                value={newCategory}
                onChange={(event) => setNewCategory(event.target.value)}
              />
              <button type="submit" className="settings-publish-btn" disabled={!newCategory.trim()}>
                <Plus size={16} /> Нэмэх
              </button>
            </form>
          </section>

          {/* ПРОФАЙЛ */}
          <section className="settings-card" id="profile">
            <div className="settings-card-heading">
              <UserRound size={18} />
              <div>
                <h3>Хувийн мэдээлэл</h3>
                <p>{admin?.fullName} · {admin?.email}</p>
              </div>
            </div>

            <form onSubmit={handleChangePassword}>
              <div className="settings-form-field">
                <label htmlFor="settings-current-password">Одоогийн нууц үг</label>
                <input
                  id="settings-current-password"
                  type="password"
                  autoComplete="current-password"
                  required
                  value={passwords.current}
                  onChange={(event) => setPasswords({ ...passwords, current: event.target.value })}
                />
              </div>
              <div className="settings-form-row">
                <div className="settings-form-field">
                  <label htmlFor="settings-new-password">Шинэ нууц үг</label>
                  <input
                    id="settings-new-password"
                    type="password"
                    autoComplete="new-password"
                    minLength={8}
                    maxLength={72}
                    required
                    value={passwords.next}
                    onChange={(event) => setPasswords({ ...passwords, next: event.target.value })}
                  />
                </div>
                <div className="settings-form-field">
                  <label htmlFor="settings-confirm-password">Давтах</label>
                  <input
                    id="settings-confirm-password"
                    type="password"
                    autoComplete="new-password"
                    minLength={8}
                    maxLength={72}
                    required
                    value={passwords.confirm}
                    onChange={(event) => setPasswords({ ...passwords, confirm: event.target.value })}
                  />
                </div>
              </div>
              <p className="settings-hint">
                8–72 тэмдэгт, том ба жижиг латин үсэг, тоо, тусгай тэмдэгт агуулна (нэвтрэх үеийн шаардлагатай ижил).
              </p>

              <div className="settings-actions">
                {passwordMessage && <span className="settings-message">{passwordMessage}</span>}
                <button type="submit" className="settings-publish-btn" disabled={savingPassword}>
                  <KeyRound size={16} />
                  {savingPassword ? 'Сольж байна...' : 'Нууц үг солих'}
                </button>
              </div>
            </form>
          </section>
        </div>
      </div>
    </div>
  )
}

export default Settings
