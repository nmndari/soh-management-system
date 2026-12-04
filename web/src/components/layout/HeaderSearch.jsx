import { useEffect, useRef, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { Search, Users, CornerDownLeft } from 'lucide-react'
import { navigationItems } from './navigation'

const isMac = typeof navigator !== 'undefined' && /Mac|iPhone|iPad/.test(navigator.platform)

/**
 * Хуудас хооронд шилжих, оршин суугч хайх.
 * ⌘K / Ctrl+K: хайлт руу орох, ↑↓: сонгох, Enter: нээх, Esc: хаах
 */
function HeaderSearch() {
  const navigate = useNavigate()
  const inputRef = useRef(null)
  const wrapperRef = useRef(null)
  const [query, setQuery] = useState('')
  const [open, setOpen] = useState(false)
  const [active, setActive] = useState(0)

  const q = query.trim().toLowerCase()
  const pages = q
    ? navigationItems.filter(
        (item) => item.label.toLowerCase().includes(q) || item.keywords.includes(q)
      )
    : navigationItems

  // Сүүлд нь "оршин суугчаас хайх" сонголт
  const results = [
    ...pages.map((item) => ({ key: item.path, label: item.label, icon: item.icon, to: item.path })),
    ...(q
      ? [{
          key: 'residents-search',
          label: `Оршин суугчаас хайх: “${query.trim()}”`,
          icon: Users,
          to: `/residents?search=${encodeURIComponent(query.trim())}`,
        }]
      : []),
  ]

  // ⌘K / Ctrl+K
  useEffect(() => {
    const onKeyDown = (event) => {
      if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === 'k') {
        event.preventDefault()
        inputRef.current?.focus()
        setOpen(true)
      }
    }
    document.addEventListener('keydown', onKeyDown)
    return () => document.removeEventListener('keydown', onKeyDown)
  }, [])

  useEffect(() => {
    const onClick = (event) => {
      if (wrapperRef.current && !wrapperRef.current.contains(event.target)) setOpen(false)
    }
    document.addEventListener('mousedown', onClick)
    return () => document.removeEventListener('mousedown', onClick)
  }, [])

  const go = (result) => {
    navigate(result.to)
    setQuery('')
    setOpen(false)
    inputRef.current?.blur()
  }

  const onKeyDown = (event) => {
    if (event.key === 'ArrowDown') {
      event.preventDefault()
      setOpen(true)
      setActive((index) => Math.min(index + 1, results.length - 1))
    } else if (event.key === 'ArrowUp') {
      event.preventDefault()
      setActive((index) => Math.max(index - 1, 0))
    } else if (event.key === 'Enter' && results[active]) {
      event.preventDefault()
      go(results[active])
    } else if (event.key === 'Escape') {
      setOpen(false)
      inputRef.current?.blur()
    }
  }

  return (
    <div className="header-search-wrapper" ref={wrapperRef}>
      <div className="header-search">
        <Search size={18} />
        <input
          ref={inputRef}
          placeholder="Хуудас, оршин суугч хайх..."
          aria-label="Хайх"
          aria-expanded={open}
          aria-controls="header-search-results"
          role="combobox"
          value={query}
          onChange={(event) => {
            setQuery(event.target.value)
            setActive(0)
            setOpen(true)
          }}
          onFocus={() => setOpen(true)}
          onKeyDown={onKeyDown}
        />
        <kbd>{isMac ? '⌘ K' : 'Ctrl K'}</kbd>
      </div>

      {open && (
        <ul className="header-search-results" id="header-search-results" role="listbox">
          {results.map((result, index) => {
            const Icon = result.icon
            return (
              <li key={result.key} role="option" aria-selected={index === active}>
                <button
                  type="button"
                  className={index === active ? 'active' : ''}
                  onMouseEnter={() => setActive(index)}
                  onClick={() => go(result)}
                >
                  <Icon size={16} />
                  <span>{result.label}</span>
                  {index === active && <CornerDownLeft size={14} className="header-search-enter" />}
                </button>
              </li>
            )
          })}
          {results.length === 0 && <li className="header-search-empty">Олдсонгүй</li>}
        </ul>
      )}
    </div>
  )
}

export default HeaderSearch
