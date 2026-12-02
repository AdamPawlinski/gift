import assert from 'node:assert/strict'
import test from 'node:test'

import { validateWishlistGiftInput } from '../utils/wishlistValidation.ts'

test('trims gift values and converts an empty description to null', () => {
  const result = validateWishlistGiftInput('  Książka  ', '   ', [' https://example.com/book '])

  assert.deepEqual(result, {
    valid: true,
    value: {
      name: 'Książka',
      description: null,
      links: ['https://example.com/book']
    }
  })
})

test('accepts 50 Unicode characters and rejects names longer than the limit', () => {
  assert.equal(validateWishlistGiftInput('🎁'.repeat(50), '', []).valid, true)
  assert.deepEqual(validateWishlistGiftInput('K'.repeat(51), '', []), {
    valid: false,
    error: 'Podaj nazwę prezentu o długości od 1 do 50 znaków.'
  })
})

test('enforces description and link count limits', () => {
  assert.equal(validateWishlistGiftInput('Książka', 'x'.repeat(500), []).valid, true)
  assert.equal(validateWishlistGiftInput('Książka', 'x'.repeat(501), []).valid, false)
  const links = Array.from({ length: 11 }, (_, index) => `https://example.com/${index}`)
  assert.equal(validateWishlistGiftInput('Książka', '', links.slice(0, 10)).valid, true)
  assert.equal(validateWishlistGiftInput('Książka', '', links).valid, false)
})

test('accepts only unique HTTP and HTTPS links', () => {
  assert.equal(validateWishlistGiftInput('Książka', '', ['ftp://example.com/book']).valid, false)
  assert.equal(validateWishlistGiftInput(
    'Książka',
    '',
    [`https://example.com/${'a'.repeat(2030)}`]
  ).valid, false)
  assert.equal(validateWishlistGiftInput('Książka', '', [
    'https://example.com',
    'https://example.com/'
  ]).valid, false)
})
