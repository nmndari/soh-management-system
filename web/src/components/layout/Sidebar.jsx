import { NavLink } from 'react-router-dom'
import { Building2 } from 'lucide-react'
import { navigation } from './navigation'

// Хэрэглэгчийн мэдээлэл, гарах товч header-ийн профайл цэсэнд байна

function Sidebar() {
  return (
    <aside className="sidebar">
      <div className="sidebar-logo">
        <div className="sidebar-logo-icon">
          <Building2 size={23} />
        </div>
        <div>
          <h2>СӨХ MANAGER</h2>
          <span>Удирдлагын систем</span>
        </div>
      </div>

      <nav className="sidebar-menu" aria-label="Үндсэн цэс">
        {navigation.map((group) => (
          <div className="sidebar-group" key={group.title}>
            <p className="sidebar-group-title">{group.title}</p>

            {group.items.map((item) => {
              const Icon = item.icon

              return (
                <NavLink
                  to={item.path}
                  key={item.path}
                  className={({ isActive }) =>
                    `sidebar-link ${isActive ? 'active' : ''}`
                  }
                >
                  <Icon size={19} strokeWidth={1.8} />
                  <span>{item.label}</span>
                </NavLink>
              )
            })}
          </div>
        ))}
      </nav>
    </aside>
  )
}

export default Sidebar
