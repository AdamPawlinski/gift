import { createClient, type Session } from '@supabase/supabase-js'

export default defineNuxtPlugin(() => {
  const { public: config } = useRuntimeConfig()
  const params = new URLSearchParams(window.location.hash.slice(1))
  const query = new URLSearchParams(window.location.search)
  const hasCallback = params.has('access_token') || params.has('error') || query.has('error')
  const recoveryCallback = params.get('type') === 'recovery' &&
    params.has('access_token') && params.has('refresh_token')
  const recoveryKey = 'password-recovery-session'
  if (hasCallback) sessionStorage.removeItem(recoveryKey)

  const supabase = createClient(config.supabaseUrl, config.supabaseAnonKey, {
    auth: { flowType: 'implicit' }
  })

  const session = useState('session', () => null as Awaited<ReturnType<typeof getSession>>)
  const recoverySession = useState<string | null>('password-recovery-session', () => sessionStorage.getItem(recoveryKey))
  const recoveryPending = useState('password-recovery-pending', () => true)

  // This only binds UI state to a session; Supabase authorizes the password update.
  function sessionKey(s: Session | null): string | null {
    if (!s) return null
    try {
      const payload = s.access_token.split('.')[1]
      if (!payload) throw new Error('Missing JWT payload')
      const claims: { session_id?: unknown } = JSON.parse(atob(payload.replace(/-/g, '+').replace(/_/g, '/')))
      if (typeof claims.session_id !== 'string' || !claims.session_id) throw new Error('Missing session ID')
      return `${s.user.id}:${claims.session_id}`
    } catch {
      console.error('Nie udało się rozpoznać sesji Supabase.')
      return null
    }
  }

  function clearRecovery() {
    recoverySession.value = null
    sessionStorage.removeItem(recoveryKey)
  }

  async function getSession() {
    const { data, error } = await supabase.auth.getSession()
    if (error) throw error
    return data.session
  }
  supabase.auth.onAuthStateChange((event, s) => {
    session.value = s
    const key = event === 'PASSWORD_RECOVERY' || recoverySession.value ? sessionKey(s) : null
    if (event === 'PASSWORD_RECOVERY' && s) {
      recoverySession.value = key
      if (key) sessionStorage.setItem(recoveryKey, key)
      else sessionStorage.removeItem(recoveryKey)
      recoveryPending.value = false
    } else if (event === 'SIGNED_OUT' || (recoverySession.value && recoverySession.value !== key)) {
      clearRecovery()
    }
  })
  supabase.auth.initialize().then(({ error }) => {
    if (error) {
      clearRecovery()
      recoveryPending.value = false
    }
  }).catch(() => {
    console.error('Nie udało się zainicjalizować sesji Supabase.')
    clearRecovery()
    recoveryPending.value = false
  })
  getSession().then((s) => {
    session.value = s
    if (recoverySession.value && recoverySession.value !== sessionKey(s)) clearRecovery()
    if (!recoveryCallback) recoveryPending.value = false
  }).catch(() => {
    console.error('Nie udało się odczytać sesji Supabase.')
    clearRecovery()
    recoveryPending.value = false
  })

  return { provide: { supabase } }
})
