import { defineComponent, reactive, ref, type Ref } from 'vue'
import { START_LOCATION } from 'vue-router'
import { flushPromises, mount } from '@vue/test-utils'
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import RequestRecovery from '../pages/forgot-password.vue'
import SetPassword from '../pages/reset-password.vue'

const mocks = vi.hoisted(() => ({
  createClient: vi.fn(),
  resetPasswordForEmail: vi.fn(),
  updateUser: vi.fn(),
  signOut: vi.fn(),
  getSession: vi.fn(),
  initialize: vi.fn(),
  onAuthStateChange: vi.fn(),
  navigateTo: vi.fn()
}))

vi.mock('@supabase/supabase-js', () => ({ createClient: mocks.createClient }))

const UForm = defineComponent({
  emits: ['submit'],
  template: '<form @submit.prevent="$emit(\'submit\')"><slot /></form>'
})
const UFormGroup = defineComponent({ template: '<div><slot /></div>' })
const UInput = defineComponent({
  props: ['modelValue'],
  emits: ['update:modelValue'],
  template: '<input :value="modelValue" @input="$emit(\'update:modelValue\', $event.target.value)">'
})
const UButton = defineComponent({
  props: ['disabled', 'loading', 'to'],
  template: '<button :disabled="disabled || loading"><slot /></button>'
})
const global = { components: { UForm, UFormGroup, UInput, UButton } }
let states: Map<string, Ref>
function makeSession(userId: string, sessionId: string) {
  return {
    user: { id: userId },
    access_token: `header.${btoa(JSON.stringify({ session_id: sessionId }))}.signature`
  }
}
const userSession = makeSession('user-1', 'session-1')
let authListener: (event: string, session: typeof userSession | null) => void

beforeEach(() => {
  vi.clearAllMocks()
  sessionStorage.clear()
  window.history.replaceState({}, '', '/')
  states = new Map()
  vi.stubGlobal('ref', ref)
  vi.stubGlobal('reactive', reactive)
  vi.stubGlobal('definePageMeta', () => {})
  vi.stubGlobal('useState', (key: string, init?: () => unknown) => {
    if (!states.has(key)) states.set(key, ref(init ? init() : undefined))
    return states.get(key)
  })
  vi.stubGlobal('navigateTo', mocks.navigateTo)
  vi.stubGlobal('useNuxtApp', () => ({
    $supabase: { auth: mocks }
  }))
  mocks.resetPasswordForEmail.mockResolvedValue({ error: null })
  mocks.updateUser.mockResolvedValue({ error: null })
  mocks.signOut.mockResolvedValue({ error: null })
  mocks.getSession.mockResolvedValue({ data: { session: null }, error: null })
  mocks.initialize.mockResolvedValue({ error: null })
  mocks.onAuthStateChange.mockImplementation((listener) => { authListener = listener })
  mocks.createClient.mockReturnValue({ auth: mocks })
})

afterEach(() => {
  localStorage.clear()
  vi.unstubAllGlobals()
  vi.resetModules()
})

describe('password recovery request', () => {
  it('sends the trimmed email and shows a generic confirmation', async () => {
    const wrapper = mount(RequestRecovery, { global })
    await wrapper.get('input').setValue('  user@example.com  ')
    await wrapper.get('form').trigger('submit')
    await flushPromises()

    expect(mocks.resetPasswordForEmail).toHaveBeenCalledWith('user@example.com', {
      redirectTo: `${window.location.origin}/reset-password`
    })
    expect(wrapper.get('[role="status"]').text()).toContain('Jeśli konto istnieje')
  })

  it.each(['response', 'network'])('shows a request error for %s failures', async (failure) => {
    if (failure === 'response') mocks.resetPasswordForEmail.mockResolvedValue({ error: new Error() })
    else mocks.resetPasswordForEmail.mockRejectedValue(new Error('offline'))
    const wrapper = mount(RequestRecovery, { global })
    await wrapper.get('input').setValue('user@example.com')
    await wrapper.get('form').trigger('submit')
    await flushPromises()

    expect(wrapper.get('[role="alert"]').text()).toContain('Nie udało się')
    expect(wrapper.find('[role="status"]').exists()).toBe(false)
  })
})

describe('new password', () => {
  it('requires a recovery session before showing the form', () => {
    states.set('password-recovery-session', ref(null))
    const wrapper = mount(SetPassword, { global })
    expect(wrapper.find('form').exists()).toBe(false)
    expect(wrapper.get('[role="alert"]').text()).toContain('nieprawidłowy lub wygasł')
  })

  it('waits for recovery callback processing', () => {
    states.set('password-recovery-session', ref(null))
    states.set('password-recovery-pending', ref(true))
    const wrapper = mount(SetPassword, { global })
    expect(wrapper.text()).toContain('Sprawdzanie linku')
    expect(wrapper.find('form').exists()).toBe(false)
  })

  it('validates matching passwords before updating', async () => {
    states.set('password-recovery-session', ref('user-1:session-1'))
    const wrapper = mount(SetPassword, { global })
    const inputs = wrapper.findAll('input')
    await inputs[0].setValue('password1')
    await inputs[1].setValue('password2')
    await wrapper.get('form').trigger('submit')

    expect(wrapper.get('[role="alert"]').text()).toContain('nie są takie same')
    expect(mocks.updateUser).not.toHaveBeenCalled()
  })

  it('updates the password, signs out locally, and goes to login', async () => {
    states.set('password-recovery-session', ref('user-1:session-1'))
    const wrapper = mount(SetPassword, { global })
    const inputs = wrapper.findAll('input')
    await inputs[0].setValue('password1')
    await inputs[1].setValue('password1')
    await wrapper.get('form').trigger('submit')
    await flushPromises()

    expect(mocks.updateUser).toHaveBeenCalledWith({ password: 'password1' })
    expect(mocks.signOut).toHaveBeenCalledWith({ scope: 'local' })
    expect(mocks.navigateTo).toHaveBeenCalledWith('/?password=changed')
  })

  it('does not sign out when the update fails', async () => {
    states.set('password-recovery-session', ref('user-1:session-1'))
    mocks.updateUser.mockResolvedValue({ error: new Error('weak password') })
    const wrapper = mount(SetPassword, { global })
    const inputs = wrapper.findAll('input')
    await inputs[0].setValue('password1')
    await inputs[1].setValue('password1')
    await wrapper.get('form').trigger('submit')
    await flushPromises()
    expect(wrapper.get('[role="alert"]').text()).toContain('Nie udało się zmienić')
    expect(mocks.signOut).not.toHaveBeenCalled()
  })

  it('allows sign-out to be retried without updating the password again', async () => {
    states.set('password-recovery-session', ref('user-1:session-1'))
    mocks.getSession.mockResolvedValue({ data: { session: userSession }, error: null })
    mocks.signOut.mockResolvedValueOnce({ error: new Error('offline') })
      .mockResolvedValueOnce({ error: null })
    const wrapper = mount(SetPassword, { global })
    const inputs = wrapper.findAll('input')
    await inputs[0].setValue('password1')
    await inputs[1].setValue('password1')
    await wrapper.get('form').trigger('submit')
    await flushPromises()

    expect(wrapper.get('[role="alert"]').text()).toContain('wylogowania')
    expect(mocks.navigateTo).not.toHaveBeenCalled()
    await wrapper.get('button').trigger('click')
    await flushPromises()
    expect(mocks.updateUser).toHaveBeenCalledTimes(1)
    expect(mocks.signOut).toHaveBeenCalledTimes(2)
    expect(mocks.navigateTo).toHaveBeenCalledWith('/?password=changed')
  })

  it('does not report successful revocation when sign-out removed the local session but returned an error', async () => {
    states.set('password-recovery-session', ref('user-1:session-1'))
    mocks.signOut.mockResolvedValue({ error: new Error('offline') })
    const wrapper = mount(SetPassword, { global })
    const inputs = wrapper.findAll('input')
    await inputs[0].setValue('password1')
    await inputs[1].setValue('password1')
    await wrapper.get('form').trigger('submit')
    await flushPromises()
    await wrapper.get('button').trigger('click')
    await flushPromises()

    expect(wrapper.get('[role="alert"]').text()).toContain('nie udało się potwierdzić jej unieważnienia')
    expect(mocks.signOut).toHaveBeenCalledTimes(1)
    expect(mocks.navigateTo).not.toHaveBeenCalled()
  })
})

describe('recovery session handling', () => {
  async function startPlugin() {
    vi.stubGlobal('defineNuxtPlugin', (callback: () => unknown) => callback)
    vi.stubGlobal('useRuntimeConfig', () => ({ public: { supabaseUrl: 'https://example.com', supabaseAnonKey: 'key' } }))
    const plugin = await import('../plugins/supabase.client')
    plugin.default({} as Parameters<typeof plugin.default>[0])
    await flushPromises()
  }

  it('waits for the recovery event and restores the matching session after refresh', async () => {
    window.history.replaceState({}, '', '/reset-password#access_token=token&refresh_token=token&type=recovery')
    mocks.getSession.mockResolvedValue({ data: { session: userSession }, error: null })
    await startPlugin()
    expect(states.get('password-recovery-pending')?.value).toBe(true)
    expect(states.get('password-recovery-session')?.value).toBeNull()
    authListener('PASSWORD_RECOVERY', userSession)
    expect(states.get('password-recovery-pending')?.value).toBe(false)
    expect(sessionStorage.getItem('password-recovery-session')).toBe('user-1:session-1')

    states.clear()
    window.history.replaceState({}, '', '/reset-password')
    await startPlugin()
    authListener('SIGNED_IN', userSession)
    expect(states.get('password-recovery-session')?.value).toBe('user-1:session-1')
  })

  it('clears stale recovery state on an expired link even with an existing session', async () => {
    sessionStorage.setItem('password-recovery-session', 'user-1:session-1')
    window.history.replaceState({}, '', '/reset-password#error=access_denied&error_code=otp_expired')
    mocks.getSession.mockResolvedValue({ data: { session: userSession }, error: null })
    mocks.initialize.mockResolvedValue({ error: new Error('expired') })
    await startPlugin()
    expect(states.get('password-recovery-session')?.value).toBeNull()
    expect(states.get('password-recovery-pending')?.value).toBe(false)
  })

  it('retains the recovery session when the real Supabase client restores it', async () => {
    const { createClient } = await vi.importActual<typeof import('@supabase/supabase-js')>('@supabase/supabase-js')
    localStorage.setItem('recovery-test-auth', JSON.stringify({
      ...userSession,
      refresh_token: 'refresh-token',
      expires_at: Math.floor(Date.now() / 1000) + 3600,
      expires_in: 3600,
      token_type: 'bearer'
    }))
    sessionStorage.setItem('password-recovery-session', 'user-1:session-1')
    const client = createClient('https://example.supabase.co', 'key', {
      auth: { storageKey: 'recovery-test-auth', autoRefreshToken: false }
    })
    mocks.createClient.mockReturnValue(client)

    await startPlugin()
    expect(states.get('password-recovery-session')?.value).toBe('user-1:session-1')
    expect(states.get('password-recovery-pending')?.value).toBe(false)
    client.auth.stopAutoRefresh()
  })

  it('accepts a recovery link processed by the real Supabase client', async () => {
    const { createClient } = await vi.importActual<typeof import('@supabase/supabase-js')>('@supabase/supabase-js')
    const params = new URLSearchParams({
      access_token: userSession.access_token,
      refresh_token: 'refresh-token',
      expires_in: '3600',
      token_type: 'bearer',
      type: 'recovery'
    })
    window.history.replaceState({}, '', `/reset-password#${params}`)
    mocks.createClient.mockImplementation(() => createClient('https://example.supabase.co', 'key', {
      auth: { storageKey: 'recovery-test-callback-auth', autoRefreshToken: false },
      global: {
        fetch: vi.fn().mockResolvedValue(new Response(JSON.stringify(userSession.user), {
          status: 200,
          headers: { 'Content-Type': 'application/json' }
        }))
      }
    }))
    await startPlugin()
    await vi.waitFor(() => {
      expect(states.get('password-recovery-session')?.value).toBe('user-1:session-1')
    })
    expect(states.get('password-recovery-pending')?.value).toBe(false)
    expect(window.location.hash).toBe('')
  })

  it('handles a legacy recovery link while Supabase processes its fragment', async () => {
    const { createClient } = await vi.importActual<typeof import('@supabase/supabase-js')>('@supabase/supabase-js')
    const params = new URLSearchParams({
      access_token: userSession.access_token,
      refresh_token: 'refresh-token',
      expires_in: '3600',
      token_type: 'bearer',
      type: 'recovery'
    })
    const hash = `#${params}`
    window.history.replaceState({}, '', `/ustaw-haslo${hash}`)
    let respond!: (response: Response) => void
    const response = new Promise<Response>(resolve => { respond = resolve })
    let client!: ReturnType<typeof createClient>
    mocks.createClient.mockImplementation(() => {
      client = createClient('https://example.supabase.co', 'key', {
        auth: { storageKey: 'legacy-recovery-test-auth', autoRefreshToken: false },
        global: { fetch: () => response }
      })
      return client
    })
    await startPlugin()
    vi.stubGlobal('useNuxtApp', () => ({ $supabase: client }))
    vi.stubGlobal('defineNuxtRouteMiddleware', (callback: (route: { path: string }) => unknown) => callback)
    const middleware = await import('../middleware/auth.global')
    const redirect = middleware.default(
      { ...START_LOCATION, path: '/ustaw-haslo', query: {}, hash },
      START_LOCATION
    )
    expect(mocks.navigateTo).not.toHaveBeenCalled()
    respond(new Response(JSON.stringify(userSession.user), {
      status: 200,
      headers: { 'Content-Type': 'application/json' }
    }))
    await redirect
    await vi.waitFor(() => {
      expect(states.get('password-recovery-session')?.value).toBe('user-1:session-1')
    })
    expect(mocks.navigateTo).toHaveBeenCalledWith(
      { path: '/reset-password', query: {}, hash: '' },
      { replace: true }
    )
  })

  it('clears recovery state when the session changes or a user signs in again', async () => {
    sessionStorage.setItem('password-recovery-session', 'user-1:session-1')
    mocks.getSession.mockResolvedValue({ data: { session: makeSession('user-2', 'session-2') }, error: null })
    await startPlugin()
    expect(states.get('password-recovery-session')?.value).toBeNull()
    authListener('PASSWORD_RECOVERY', userSession)
    authListener('SIGNED_IN', makeSession('user-1', 'another-session'))
    expect(states.get('password-recovery-session')?.value).toBeNull()
    expect(sessionStorage.getItem('password-recovery-session')).toBeNull()
  })
})

describe('recovery routes', () => {
  it.each([
    ['/', false, undefined],
    ['/register', false, undefined],
    ['/register', true, '/panel'],
    ['/panel', false, '/']
  ])('keeps auth guard behavior for %s when logged in: %s', async (path, loggedIn, destination) => {
    vi.stubGlobal('defineNuxtRouteMiddleware', (callback: (route: { path: string }) => unknown) => callback)
    vi.stubGlobal('useAuth', () => ({ isLoggedIn: async () => loggedIn }))
    const middleware = await import('../middleware/auth.global')
    await middleware.default({ ...START_LOCATION, path }, START_LOCATION)
    if (destination) expect(mocks.navigateTo).toHaveBeenCalledWith(destination)
    else expect(mocks.navigateTo).not.toHaveBeenCalled()
  })

  it.each(['/forgot-password', '/reset-password'])('allows %s without redirecting', async (path) => {
    vi.stubGlobal('defineNuxtRouteMiddleware', (callback: (route: { path: string }) => unknown) => callback)
    const middleware = await import('../middleware/auth.global')
    await middleware.default(
      { path } as Parameters<typeof middleware.default>[0],
      {} as Parameters<typeof middleware.default>[1]
    )
    expect(mocks.navigateTo).not.toHaveBeenCalled()
  })

  it.each([
    ['/rejestracja', '/register'],
    ['/przypomnij-haslo', '/forgot-password'],
    ['/ustaw-haslo', '/reset-password']
  ])('redirects %s to %s without losing query and hash', async (path, destination) => {
    vi.stubGlobal('defineNuxtRouteMiddleware', (callback: (route: { path: string }) => unknown) => callback)
    window.history.replaceState({}, '', `${path}?source=email#error=expired`)
    const middleware = await import('../middleware/auth.global')
    await middleware.default(
      { ...START_LOCATION, path, query: { source: 'email' }, hash: '#error=expired' },
      {} as Parameters<typeof middleware.default>[1]
    )
    expect(mocks.navigateTo).toHaveBeenCalledWith(
      { path: destination, query: { source: 'email' }, hash: '#error=expired' },
      { replace: true }
    )
  })

  it('does not reintroduce a recovery fragment consumed by Supabase', async () => {
    vi.stubGlobal('defineNuxtRouteMiddleware', (callback: (route: { path: string }) => unknown) => callback)
    const hash = '#access_token=token&refresh_token=token&type=recovery'
    window.history.replaceState({}, '', `/ustaw-haslo${hash}`)
    mocks.initialize.mockImplementationOnce(async () => {
      window.history.replaceState({}, '', '/ustaw-haslo')
      return { error: null }
    })
    const middleware = await import('../middleware/auth.global')
    await middleware.default(
      { ...START_LOCATION, path: '/ustaw-haslo', query: {}, hash },
      {} as Parameters<typeof middleware.default>[1]
    )
    expect(mocks.navigateTo).toHaveBeenCalledWith(
      { path: '/reset-password', query: {}, hash: '' },
      { replace: true }
    )
  })
})
