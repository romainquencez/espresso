const relative = new Intl.RelativeTimeFormat('fr-FR', { numeric: 'auto' })
const sameYear = new Intl.DateTimeFormat('fr-FR', { day: 'numeric', month: 'short' })
const otherYear = new Intl.DateTimeFormat('fr-FR', {
  day: 'numeric',
  month: 'short',
  year: 'numeric',
})

/**
 * Date courte et lisible pour les métadonnées d'un article :
 * « à l'instant », « il y a 5 min », « hier », puis « 12 mars ».
 */
export default function relativeTime(value: string): string {
  const date = new Date(value)
  if (Number.isNaN(date.getTime())) return ''

  const seconds = (date.getTime() - Date.now()) / 1000
  const elapsed = Math.abs(seconds)

  if (elapsed < 60) return "à l'instant"
  if (elapsed < 3600) return relative.format(Math.round(seconds / 60), 'minute')
  if (elapsed < 86400) return relative.format(Math.round(seconds / 3600), 'hour')
  if (elapsed < 6 * 86400) return relative.format(Math.round(seconds / 86400), 'day')

  const now = new Date()
  return date.getFullYear() === now.getFullYear() ? sameYear.format(date) : otherYear.format(date)
}
