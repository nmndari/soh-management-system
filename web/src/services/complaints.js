import { api } from './api'
import { filterValue } from './labels'

export const COMPLAINT_STATUS = {
  new: 'Шинэ',
  in_progress: 'Шийдвэрлэж байна',
  resolved: 'Шийдвэрлэсэн',
  rejected: 'Татгалзсан',
}

export const COMPLAINT_TYPE = {
  complaint: 'Санал гомдол',
  maintenance: 'Засварын хүсэлт',
}

const codeOf = (map, label) => Object.keys(map).find((key) => map[key] === label)

const labels = (map) => ({ toLabel: (code) => map[code] ?? code, toCode: (label) => codeOf(map, label) ?? label })
const statusLabels = labels(COMPLAINT_STATUS)
const typeLabels = labels(COMPLAINT_TYPE)

const toView = (c) => ({
  ...c,
  statusCode: c.status,
  status: statusLabels.toLabel(c.status),
  typeCode: c.type,
  type: typeLabels.toLabel(c.type),
})

export async function listComplaints({ search, type, status }) {
  const res = await api.get('/complaints', {
    search,
    type: filterValue(type, 'Бүх төрөл', typeLabels),
    status: filterValue(status, 'Бүх төлөв', statusLabels),
    limit: 100,
  })
  return { items: res.data.map(toView), total: res.meta.total }
}

export const getComplaintStats = async () => (await api.get('/complaints/stats')).data
export const getComplaint = async (id) => toView((await api.get(`/complaints/${id}`)).data)

export const updateComplaintStatus = async (id, statusCode) =>
  toView((await api.patch(`/complaints/${id}/status`, { status: statusCode })).data)

export const replyToComplaint = async (id, message) =>
  toView((await api.post(`/complaints/${id}/replies`, { message })).data)
