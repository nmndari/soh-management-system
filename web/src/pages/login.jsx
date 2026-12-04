
import { useState } from 'react'
import { Navigate, useNavigate } from 'react-router-dom'
import {
  Building2,
  Eye,
  EyeOff,
  LockKeyhole,
  Mail,
  ArrowRight,
} from 'lucide-react'
import './Login.css'
import { login } from '../services/auth'
import { isLoggedIn } from '../services/api'

function Login() {
  const navigate = useNavigate()

  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [showPassword, setShowPassword] = useState(false)
  const [rememberMe, setRememberMe] = useState(false)
  const [submitting, setSubmitting] = useState(false)
  const [error, setError] = useState('')
  const [showForgot, setShowForgot] = useState(false)

  const validatePassword = (value) => {
    if (value.length < 8) return 'Нууц үг 8-аас доошгүй тэмдэгттэй байна.'
    if (value.length > 72) return 'Нууц үг 72 тэмдэгтээс уртгүй байна.'
    if (!/[a-z]/.test(value)) return 'Нууц үг жижиг латин үсэг агуулсан байна.'
    if (!/[A-Z]/.test(value)) return 'Нууц үг том латин үсэг агуулсан байна.'
    if (!/\d/.test(value)) return 'Нууц үг тоо агуулсан байна.'
    if (!/[^A-Za-z0-9]/.test(value)) return 'Нууц үг тусгай тэмдэгт агуулсан байна.'
    return ''
  }

  const handleSubmit = async (e) => {
    e.preventDefault()
    setError('')
    const passwordValidationError = validatePassword(password)
    if (passwordValidationError) {
      setError(passwordValidationError)
      return
    }
    setSubmitting(true)

    try {
      await login(email, password, rememberMe)
      navigate('/dashboard')
    } catch (err) {
      setError(err.message)
    } finally {
      setSubmitting(false)
    }
  }

  // Аль хэдийн нэвтэрсэн бол шууд самбар руу
  if (isLoggedIn()) {
    return <Navigate to="/dashboard" replace />
  }


  return (
    <main className="login-page">
      <section className="login-brand-panel">
        <div className="login-brand">
          <div className="login-brand-icon">
            <Building2 size={27} />
          </div>
          <span>СӨХ MANAGER</span>
        </div>

        <div className="brand-content">
          <span className="brand-label">УДИРДЛАГЫН СИСТЕМ</span>
          <h1>
            Таны СӨХ-ийн
            <br />
            үйл ажиллагаа
            <br />
            <span>нэг дор.</span>
          </h1>
          <p>
            Оршин суугчид, санхүүгийн тайлан,
            зарлал болон СӨХ-ийн өдөр тутмын
            үйл ажиллагааг нэг системээс удирдаарай.
          </p>
        </div>

        <div className="brand-footer">
          © 2026 СӨХ Manager. Бүх эрх хуулиар хамгаалагдсан.
        </div>
      </section>

      <section className="login-form-panel">
        <div className="login-form-container">
          <div className="mobile-brand">
            <Building2 size={25} />
            <strong>СӨХ MANAGER</strong>
          </div>

          <div className="login-heading">
            <span>ТАВТАЙ МОРИЛ</span>
            <h2>Нэвтрэх</h2>
            <p>
              Удирдлагын системд нэвтрэхийн тулд
              мэдээллээ оруулна уу.
            </p>
          </div>

          <form onSubmit={handleSubmit}>
            <div className="form-field">
              <label htmlFor="email">И-мэйл хаяг</label>
              <div className="input-wrapper">
                <Mail size={19} />
                <input
                  id="email"
                  type="email"
                  placeholder="name@example.com"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  required
                />
              </div>
            </div>

            <div className="form-field">
              <label htmlFor="password">Нууц үг</label>
              <div className="input-wrapper">
                <LockKeyhole size={19} />
                <input
                  id="password"
                  type={showPassword ? 'text' : 'password'}
                  placeholder="Нууц үгээ оруулна уу"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  minLength={8}
                  maxLength={72}
                  required
                />
                <button
                  type="button"
                  className="password-toggle"
                  onClick={() => setShowPassword(!showPassword)}
                  aria-label={showPassword ? 'Нууц үг нуух' : 'Нууц үг харах'}
                >
                  {showPassword
                    ? <EyeOff size={19} />
                    : <Eye size={19} />}
                </button>
              </div>
              <p className="password-hint">
                8–72 тэмдэгт, том ба жижиг латин үсэг, тоо, тусгай тэмдэгт ашиглана уу.
              </p>
            </div>

            <div className="login-options">
              <label className="remember-option">
                <input
                  type="checkbox"
                  checked={rememberMe}
                  onChange={(e) => setRememberMe(e.target.checked)}
                />
                Намайг сана
              </label>

              <button
                type="button"
                className="forgot-button"
                aria-expanded={showForgot}
                onClick={() => setShowForgot((prev) => !prev)}
              >
                Нууц үг мартсан?
              </button>
            </div>

            {showForgot && (
              <div className="login-info" role="status">
                Нууц үгээ сэргээхийн тулд СӨХ-ийн системийн админд хандана уу.
                Админ таны нууц үгийг шинэчилж өгнө. Нэвтэрсний дараа
                Тохиргоо → Хувийн мэдээлэл хэсгээс өөрийн нууц үгээ сольж болно.
              </div>
            )}

            {error && (
              <p className="login-error" role="alert">
                {error}
              </p>
            )}

            <button type="submit" className="login-button" disabled={submitting}>
              {submitting ? 'Нэвтэрч байна...' : 'Нэвтрэх'}
              <ArrowRight size={18} />
            </button>
          </form>

          <p className="login-help">
            Нэвтрэх эрхтэй холбоотой асуудал гарвал
            СӨХ-ийн системийн админтай холбогдоно уу.
          </p>
        </div>
      </section>
    </main>
  )
}

export default Login
