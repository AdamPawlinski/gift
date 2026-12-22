export interface WishlistGift {
  id: string
  name: string
  description: string | null
  links: string[]
}

export interface Wishlist {
  exists: boolean
  gifts: WishlistGift[]
}

export interface WishlistGiftInput {
  name: string
  description: string | null
  links: string[]
}

export type WishlistNotification = 'sent' | 'not_applicable' | 'failed'

export interface WishlistMutationResponse {
  notification: WishlistNotification
}
