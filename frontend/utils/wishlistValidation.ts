export interface ValidatedWishlistGift {
  name: string
  description: string | null
  links: string[]
}

export type WishlistGiftValidation =
  | { valid: true, value: ValidatedWishlistGift }
  | { valid: false, error: string }

const characterCount = (value: string) => Array.from(value).length

export function validateWishlistGiftInput(
  name: string,
  description: string,
  links: string[]
): WishlistGiftValidation {
  const cleanName = name.trim()
  const cleanDescription = description.trim()
  const cleanLinks = links.map(link => link.trim()).filter(Boolean)

  if (!cleanName || characterCount(cleanName) > 50) {
    return { valid: false, error: 'Podaj nazwę prezentu o długości od 1 do 50 znaków.' }
  }
  if (characterCount(cleanDescription) > 500) {
    return { valid: false, error: 'Opis może mieć maksymalnie 500 znaków.' }
  }
  if (cleanLinks.length > 10) {
    return { valid: false, error: 'Możesz dodać maksymalnie 10 linków.' }
  }

  const normalizedLinks: string[] = []
  for (const link of cleanLinks) {
    let parsed: URL
    try {
      parsed = new URL(link)
    } catch {
      return { valid: false, error: 'Każdy link musi być prawidłowym adresem HTTP lub HTTPS.' }
    }
    const normalizedLink = parsed.toString()
    if (
      !['http:', 'https:'].includes(parsed.protocol)
      || characterCount(normalizedLink) > 2048
    ) {
      return { valid: false, error: 'Każdy link musi być prawidłowym adresem HTTP lub HTTPS.' }
    }
    normalizedLinks.push(normalizedLink)
  }
  if (new Set(normalizedLinks).size !== normalizedLinks.length) {
    return { valid: false, error: 'Linki nie mogą się powtarzać.' }
  }

  return {
    valid: true,
    value: {
      name: cleanName,
      description: cleanDescription || null,
      links: normalizedLinks
    }
  }
}
