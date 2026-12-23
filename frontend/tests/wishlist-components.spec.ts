import { computed, defineComponent, h, nextTick, onMounted, ref } from 'vue'
import { flushPromises, mount } from '@vue/test-utils'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import WishlistGiftForm from '../components/WishlistGiftForm.vue'
import WishlistManager from '../components/WishlistManager.vue'
import WishlistPanelControls from '../components/WishlistPanelControls.vue'
import WishlistViewer from '../components/WishlistViewer.vue'
import Panel from '../pages/panel.vue'

const { api } = vi.hoisted(() => ({ api: vi.fn() }))
vi.mock('~/composables/useApi', () => ({
  useApi: () => api,
  apiErrorDetail: (error: { data?: { detail?: string } }) => error?.data?.detail
}))

const UButton = defineComponent({
  props: ['disabled', 'loading'],
  setup: (props, { attrs, slots }) => () => h(
    'button',
    { ...attrs, disabled: props.disabled || props.loading },
    slots.default?.()
  )
})
const UModal = defineComponent({
  props: ['modelValue'],
  setup: (props, { slots }) => () => props.modelValue ? h('div', slots.default?.()) : null
})
const UCard = defineComponent({
  setup: (_, { slots }) => () => h('div', [slots.header?.(), slots.default?.()])
})
const components = { UButton, UModal, UCard, WishlistGiftForm, WishlistManager, WishlistViewer }
const global = { components }

const gift = {
  id: 'gift-1',
  name: 'Książka',
  description: 'Powieść fantasy',
  links: ['https://example.com/ksiazka', 'https://example.com/inny-sklep']
}

function button(wrapper: ReturnType<typeof mount>, text: string) {
  const result = wrapper.findAll('button').find(item => item.text().includes(text))
  if (!result) throw new Error(`Button not found: ${text}`)
  return result
}

beforeEach(() => {
  api.mockReset()
})

afterEach(() => {
  vi.unstubAllGlobals()
})

describe('user panel', () => {
  it.each([
    ['not_started', false, false],
    ['finished', false, false],
    ['finished', true, true]
  ])('enables recipient access for status %s and participation %s', async (status, participated, allowed) => {
    vi.stubGlobal('ref', ref)
    vi.stubGlobal('computed', computed)
    vi.stubGlobal('onMounted', onMounted)
    vi.stubGlobal('useApi', () => api)
    vi.stubGlobal('useAuth', () => ({ signOut: vi.fn() }))
    vi.stubGlobal('useToast', () => ({ add: vi.fn() }))
    api.mockImplementation((path: string) => {
      if (path === '/me') {
        return Promise.resolve({ id: 'user-1', username: 'Ala', is_master: false })
      }
      if (path === '/lottery/current') {
        return Promise.resolve({ status, participated, receiver_username: participated ? 'Ola' : null })
      }
      throw new Error(`Unexpected request: ${path}`)
    })
    const controlsStub = defineComponent({
      props: ['canViewRecipient'],
      template: '<div />'
    })
    const wrapper = mount(Panel, {
      global: {
        components: { ...components, WishlistPanelControls: controlsStub },
        stubs: { UInput: true, UFormGroup: true, UForm: true, URadioGroup: true }
      }
    })
    await flushPromises()

    expect(wrapper.text()).toContain('Witaj Ala')
    expect(wrapper.findComponent(controlsStub).props('canViewRecipient')).toBe(allowed)
  })
})

describe('wishlist panel controls', () => {
  it('shows loading, then creation and recipient controls only when allowed', async () => {
    let finish!: (value: unknown) => void
    api.mockReturnValue(new Promise(resolve => { finish = resolve }))
    const wrapper = mount(WishlistPanelControls, { props: { canViewRecipient: false }, global })

    expect(wrapper.text()).toContain('Ładowanie listy życzeń')
    expect(wrapper.text()).not.toContain('Zobacz listę życzeń')
    finish({ exists: false, gifts: [] })
    await flushPromises()
    expect(wrapper.text()).toContain('Utwórz listę życzeń')

    await wrapper.setProps({ canViewRecipient: true })
    expect(wrapper.text()).toContain('Zobacz listę życzeń')
  })

  it('opens an existing list and reports a load error with a retry option', async () => {
    api.mockResolvedValueOnce({ exists: true, gifts: [] })
    const wrapper = mount(WishlistPanelControls, { props: { canViewRecipient: false }, global })
    await flushPromises()
    expect(wrapper.text()).toContain('Otwórz listę życzeń')
    await button(wrapper, 'Otwórz listę życzeń').trigger('click')
    expect(wrapper.findComponent(WishlistManager).props('open')).toBe(true)

    api.mockRejectedValueOnce(new Error('offline'))
    const failed = mount(WishlistPanelControls, { props: { canViewRecipient: false }, global })
    await flushPromises()
    expect(failed.text()).toContain('Nie udało się wczytać listy życzeń.')
    expect(failed.text()).toContain('Ponów próbę')
  })

  it('shows a warning when a saved wishlist notification fails', async () => {
    api.mockResolvedValueOnce({ exists: false, gifts: [] })
      .mockResolvedValueOnce({ notification: 'failed' })
      .mockResolvedValueOnce({ exists: true, gifts: [] })
      .mockResolvedValueOnce({ exists: true, gifts: [] })
    const wrapper = mount(WishlistPanelControls, { props: { canViewRecipient: true }, global })
    await flushPromises()
    await button(wrapper, 'Utwórz listę życzeń').trigger('click')
    await flushPromises()

    expect(wrapper.text()).toContain('Zmiany zapisano, ale nie udało się powiadomić')
    expect(wrapper.findComponent(WishlistManager).props('open')).toBe(true)
  })
})

describe('recipient wishlist', () => {
  it('distinguishes missing and empty lists and reloads when reopened', async () => {
    api.mockResolvedValueOnce({ exists: false, gifts: [] })
      .mockResolvedValueOnce({ exists: true, gifts: [] })
    const wrapper = mount(WishlistViewer, { props: { open: false }, global })

    await wrapper.setProps({ open: true })
    await flushPromises()
    expect(wrapper.text()).toContain('Ta osoba nie utworzyła jeszcze listy życzeń.')
    await wrapper.setProps({ open: false })
    await wrapper.setProps({ open: true })
    await flushPromises()
    expect(wrapper.text()).toContain('Lista życzeń jest pusta.')
    expect(api).toHaveBeenCalledTimes(2)
    expect(api).toHaveBeenCalledWith('/wishlist/recipient')
  })

  it('renders gift details and safe links without owner controls', async () => {
    api.mockResolvedValue({ exists: true, gifts: [gift] })
    const wrapper = mount(WishlistViewer, { props: { open: false }, global })
    await wrapper.setProps({ open: true })
    await flushPromises()

    expect(wrapper.text()).toContain(gift.name)
    expect(wrapper.text()).toContain(gift.description)
    const links = wrapper.findAll('a')
    expect(links.map(link => link.attributes('href'))).toEqual(gift.links)
    expect(links[0].attributes('target')).toBe('_blank')
    expect(links[0].attributes('rel')).toBe('noopener noreferrer')
    expect(wrapper.text()).not.toContain('Edytuj')
    expect(wrapper.text()).not.toContain('Usuń')
  })

  it('shows loading and a retryable error', async () => {
    let reject!: (reason: Error) => void
    api.mockReturnValueOnce(new Promise((_, fail) => { reject = fail }))
      .mockResolvedValueOnce({ exists: true, gifts: [] })
    const wrapper = mount(WishlistViewer, { props: { open: false }, global })
    await wrapper.setProps({ open: true })
    expect(wrapper.text()).toContain('Ładowanie listy życzeń')
    reject(new Error('offline'))
    await flushPromises()
    expect(wrapper.get('[role="alert"]').text()).toContain('Nie udało się wczytać')
    await button(wrapper, 'Spróbuj ponownie').trigger('click')
    await flushPromises()
    expect(wrapper.text()).toContain('Lista życzeń jest pusta.')
  })

  it('displays changes made by the recipient after reopening', async () => {
    api.mockResolvedValueOnce({ exists: true, gifts: [gift] })
      .mockResolvedValueOnce({ exists: true, gifts: [{ ...gift, name: 'Gra planszowa' }] })
    const wrapper = mount(WishlistViewer, { props: { open: false }, global })
    await wrapper.setProps({ open: true })
    await flushPromises()
    expect(wrapper.text()).toContain('Książka')
    await wrapper.setProps({ open: false })
    await wrapper.setProps({ open: true })
    await flushPromises()
    expect(wrapper.text()).toContain('Gra planszowa')
    expect(wrapper.text()).not.toContain('Książka')
  })
})

describe('wishlist manager', () => {
  it('shows an empty list and opens the gift form', async () => {
    api.mockResolvedValue({ exists: true, gifts: [] })
    const wrapper = mount(WishlistManager, { props: { open: false }, global })
    await wrapper.setProps({ open: true })
    await flushPromises()
    expect(wrapper.text()).toContain('Lista jest pusta.')
    expect(wrapper.text()).toContain('Usuń całą listę')
    await button(wrapper, 'Dodaj prezent').trigger('click')
    expect(wrapper.findComponent(WishlistGiftForm).exists()).toBe(true)
    expect(wrapper.text()).toContain('Nazwa prezentu')
  })

  it('renders gifts, opens the populated edit form, and confirms deletion', async () => {
    api.mockResolvedValue({ exists: true, gifts: [gift] })
    const wrapper = mount(WishlistManager, { props: { open: false }, global })
    await wrapper.setProps({ open: true })
    await flushPromises()
    expect(wrapper.text()).toContain(gift.name)
    expect(wrapper.text()).toContain(gift.description)
    expect(wrapper.findAll('a').map(link => link.attributes('href'))).toEqual(gift.links)
    await button(wrapper, 'Usuń').trigger('click')
    expect(wrapper.text()).toContain('Czy na pewno usunąć ten prezent?')
    await button(wrapper, 'Anuluj').trigger('click')
    await button(wrapper, 'Edytuj').trigger('click')
    expect((wrapper.get('input[aria-label="Nazwa prezentu"]').element as HTMLInputElement).value)
      .toBe(gift.name)
    expect((wrapper.get('textarea[aria-label="Opis"]').element as HTMLTextAreaElement).value)
      .toBe(gift.description)
  })

  it('blocks adding a gift when the list is full', async () => {
    api.mockResolvedValue({
      exists: true,
      gifts: Array.from({ length: 50 }, (_, index) => ({ ...gift, id: String(index) }))
    })
    const wrapper = mount(WishlistManager, { props: { open: false }, global })
    await wrapper.setProps({ open: true })
    await flushPromises()
    expect(button(wrapper, 'Dodaj prezent').attributes('disabled')).toBeDefined()
    expect(wrapper.text()).toContain('Lista może zawierać maksymalnie 50 prezentów.')
  })

  it('keeps form input and shows a save error', async () => {
    api.mockResolvedValueOnce({ exists: true, gifts: [] })
      .mockRejectedValueOnce(new Error('offline'))
    const wrapper = mount(WishlistManager, { props: { open: false }, global })
    await wrapper.setProps({ open: true })
    await flushPromises()
    await button(wrapper, 'Dodaj prezent').trigger('click')
    await wrapper.get('input[aria-label="Nazwa prezentu"]').setValue('Książka')
    await wrapper.get('form').trigger('submit')
    await flushPromises()
    expect(wrapper.get('[role="alert"]').text()).toContain('Nie udało się zapisać zmian')
    expect((wrapper.get('input[aria-label="Nazwa prezentu"]').element as HTMLInputElement).value)
      .toBe('Książka')
  })

  it('shows a loading state and a retryable error when the list cannot be loaded', async () => {
    let reject!: (reason: Error) => void
    api.mockReturnValueOnce(new Promise((_, fail) => { reject = fail }))
      .mockResolvedValueOnce({ exists: false, gifts: [] })
    const wrapper = mount(WishlistManager, { props: { open: false }, global })
    await wrapper.setProps({ open: true })
    expect(wrapper.text()).toContain('Ładowanie listy życzeń')
    reject(new Error('offline'))
    await flushPromises()
    expect(wrapper.get('[role="alert"]').text()).toContain('Nie udało się wczytać')
    await button(wrapper, 'Spróbuj ponownie').trigger('click')
    await flushPromises()
    expect(wrapper.text()).toContain('Ta lista życzeń już nie istnieje.')
  })

  it('asks for confirmation before deleting the entire list', async () => {
    api.mockResolvedValue({ exists: true, gifts: [] })
    const wrapper = mount(WishlistManager, { props: { open: false }, global })
    await wrapper.setProps({ open: true })
    await flushPromises()
    await button(wrapper, 'Usuń całą listę').trigger('click')
    expect(wrapper.text()).toContain('Czy na pewno usunąć całą listę życzeń?')
    expect(api).toHaveBeenCalledTimes(1)
    await button(wrapper, 'Anuluj').trigger('click')
    expect(wrapper.text()).not.toContain('Czy na pewno usunąć całą listę życzeń?')
  })
})

describe('gift form', () => {
  it('displays validation errors and submits gift details', async () => {
    const wrapper = mount(WishlistGiftForm, { props: { gift: null, saving: false } })
    await wrapper.get('form').trigger('submit')
    expect(wrapper.get('[role="alert"]').text()).toContain('Podaj nazwę prezentu')
    await wrapper.get('input[aria-label="Nazwa prezentu"]').setValue('Książka')
    await wrapper.get('textarea[aria-label="Opis"]').setValue('Fantasy')
    await button(wrapper, 'Dodaj link').trigger('click')
    await wrapper.get('input[aria-label="Link 1"]').setValue('ftp://example.com')
    await wrapper.get('form').trigger('submit')
    expect(wrapper.get('[role="alert"]').text()).toContain('HTTP lub HTTPS')
    await wrapper.get('input[aria-label="Link 1"]').setValue('https://example.com/book')
    await wrapper.get('form').trigger('submit')
    expect(wrapper.emitted('save')?.[0]).toEqual([{
      name: 'Książka',
      description: 'Fantasy',
      links: ['https://example.com/book']
    }])
    expect(wrapper.find('[role="alert"]').exists()).toBe(false)
  })

  it('shows saving state and limits link fields', async () => {
    const wrapper = mount(WishlistGiftForm, { props: { gift: null, saving: false } })
    for (let i = 0; i < 10; i++) await button(wrapper, 'Dodaj link').trigger('click')
    expect(button(wrapper, 'Dodaj link').attributes('disabled')).toBeDefined()
    expect(wrapper.findAll('input[inputmode="url"]')).toHaveLength(10)
    await wrapper.setProps({ saving: true })
    await nextTick()
    expect(button(wrapper, 'Zapisywanie').attributes('disabled')).toBeDefined()
  })
})
