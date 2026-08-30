/**
 * Teinte stable (0-359) dérivée d'une chaîne, pour donner à chaque source
 * une couleur de monogramme reconnaissable d'une session à l'autre.
 */
export default function getHue(value: string | null | undefined): number {
  if (!value) return 24
  let hash = 0
  for (let i = 0; i < value.length; i++) {
    hash = (hash * 31 + value.charCodeAt(i)) % 360
  }
  return hash
}

/** Première lettre significative d'un titre, pour le monogramme. */
export function getInitial(value: string | null | undefined): string {
  if (!value) return '•'
  const match = value.trim().match(/\p{L}|\p{N}/u)
  return match ? match[0].toUpperCase() : '•'
}
