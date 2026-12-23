export default defineNuxtRouteMiddleware(async (to) => {
  const legacyPaths: Record<string, string> = {
    '/rejestracja': '/register',
    '/przypomnij-haslo': '/forgot-password',
    '/ustaw-haslo': '/reset-password'
  }
  const destination = legacyPaths[to.path]
  if (destination) {
    let hash = to.hash
    if (to.path === '/ustaw-haslo' && window.location.pathname === to.path) {
      // Let Supabase consume recovery tokens before choosing the redirect fragment.
      await useNuxtApp().$supabase.auth.initialize()
      hash = window.location.hash
    }
    return navigateTo({ path: destination, query: to.query, hash }, { replace: true })
  }

  if (to.path === '/forgot-password' || to.path === '/reset-password') return

  const loggedIn = await useAuth().isLoggedIn()
  const isPublic = to.path === '/' || to.path === '/register'

  if (!loggedIn && !isPublic) return navigateTo('/')
  if (loggedIn && isPublic) return navigateTo('/panel')
})
