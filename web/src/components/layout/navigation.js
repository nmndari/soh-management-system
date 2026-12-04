import {
  LayoutDashboard,
  Users,
  ChartNoAxesCombined,
  Receipt,
  Megaphone,
  CalendarDays,
  Vote,
  MessageSquare,
  Settings,
} from 'lucide-react'

// Sidebar болон header-ийн хайлт хоёулаа энэ жагсаалтыг ашиглана.
// keywords: хайлтад тааруулах нэмэлт үгс
export const navigation = [
  {
    title: 'ЕРӨНХИЙ',
    items: [
      { label: 'Хянах самбар', icon: LayoutDashboard, path: '/dashboard', keywords: 'dashboard нүүр самбар' },
    ],
  },
  {
    title: 'УДИРДЛАГА',
    items: [
      { label: 'Оршин суугчид', icon: Users, path: '/residents', keywords: 'оршин суугч төлбөр айл тоот' },
      { label: 'Зардлын бүртгэл', icon: Receipt, path: '/expenses', keywords: 'зардал зарлага' },
      { label: 'Санхүүгийн тайлан', icon: ChartNoAxesCombined, path: '/reports', keywords: 'тайлан орлого санхүү' },
    ],
  },
  {
    title: 'ҮЙЛ АЖИЛЛАГАА',
    items: [
      { label: 'Зарлал мэдээлэл', icon: Megaphone, path: '/announcements', keywords: 'зарлал мэдээ' },
      { label: 'Хурлын мэдээлэл', icon: CalendarDays, path: '/meetings', keywords: 'хурал уулзалт' },
      { label: 'Санал асуулга', icon: Vote, path: '/voting', keywords: 'санал асуулга судалгаа' },
      { label: 'Санал гомдол', icon: MessageSquare, path: '/complaints', keywords: 'гомдол засвар хүсэлт' },
      { label: 'Тохиргоо', icon: Settings, path: '/settings', keywords: 'тохиргоо ангилал хураамж нууц үг профайл' },
    ],
  },
]

export const navigationItems = navigation.flatMap((group) => group.items)
