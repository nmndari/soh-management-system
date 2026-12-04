import { api, getAuth } from './api'
import { clearCategoryCache } from './categories'

export const CATEGORY_TYPES = {
  expense: 'Зардал',
  income: 'Орлого',
  announcement: 'Зарлал',
  complaint: 'Санал гомдол',
}

export const getSettings = async () => (await api.get('/settings')).data

export const saveSettings = async (form) =>
  (
    await api.put('/settings', {
      name: form.name,
      address: form.address || null,
      phone: form.phone || null,
      email: form.email || null,
      entranceCount: Number(form.entranceCount),
      monthlyFee: Number(form.monthlyFee),
      feeDueDay: Number(form.feeDueDay),
      bankName: form.bankName || null,
      bankAccount: form.bankAccount || null,
    })
  ).data

/* ---------- Ангилал ---------- */

export const listAllCategories = async () => (await api.get('/settings/categories')).data

export async function createCategory(type, name) {
  const { data } = await api.post('/settings/categories', { type, name })
  clearCategoryCache(type)
  return data
}

export async function renameCategory(category, name) {
  const { data } = await api.put(`/settings/categories/${category.id}`, { name })
  clearCategoryCache(category.type)
  return data
}

export async function deleteCategory(category) {
  await api.del(`/settings/categories/${category.id}`)
  clearCategoryCache(category.type)
}

/* ---------- Сарын төлбөр ---------- */

export const generateMonthlyCharges = async (period) =>
  (await api.post('/fee-charges/generate', { period })).data

/* ---------- Нууц үг ---------- */

// Одоогийн төхөөрөмжийн нэвтрэлтийг хадгалж, бусад төхөөрөмжийг гаргана
export const changePassword = (currentPassword, newPassword) =>
  api.put('/auth/change-password', {
    currentPassword,
    newPassword,
    refreshToken: getAuth()?.refreshToken,
  })
