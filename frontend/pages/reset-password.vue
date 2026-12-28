<template>
  <div class="space-y-4">
    <h1 class="text-xl font-bold">
      Ustaw nowe hasło
    </h1>
    <template v-if="passwordUpdated">
      <p>Hasło zostało zmienione.</p>
      <p v-if="logoutError === 'retry'" role="alert" class="text-red-500 text-sm">
        Nie udało się potwierdzić wylogowania. Spróbuj ponownie.
      </p>
      <p v-if="logoutError === 'unconfirmed'" role="alert" class="text-red-500 text-sm">
        Sesja została usunięta z tej przeglądarki, ale nie udało się potwierdzić jej unieważnienia na serwerze.
      </p>
      <UButton v-if="logoutError === 'unconfirmed'" to="/">
        Wróć do logowania
      </UButton>
      <UButton v-else :loading="loading" :disabled="loading" @click="finishSignOut">
        Wróć do logowania
      </UButton>
    </template>
    <p v-else-if="recoveryPending">
      Sprawdzanie linku...
    </p>
    <template v-else-if="!recoverySession">
      <p role="alert">
        Link jest nieprawidłowy lub wygasł. Poproś o nowy link.
      </p>
      <UButton to="/forgot-password">
        Wyślij nowy link
      </UButton>
    </template>
    <UForm v-else :state="state" class="space-y-4" @submit="onSubmit">
      <UFormGroup label="Nowe hasło" name="password">
        <UInput v-model="state.password" type="password" autocomplete="new-password" minlength="6" maxlength="72" required />
      </UFormGroup>
      <UFormGroup label="Powtórz nowe hasło" name="confirmation">
        <UInput v-model="state.confirmation" type="password" autocomplete="new-password" required />
      </UFormGroup>
      <p v-if="error" role="alert" class="text-red-500 text-sm">
        {{ error }}
      </p>
      <UButton type="submit" :loading="loading" :disabled="loading">
        Zmień hasło
      </UButton>
    </UForm>
  </div>
</template>

<script setup lang="ts">
definePageMeta({ alias: ['/ustaw-haslo'] })

const { $supabase } = useNuxtApp()
const recoverySession = useState<string | null>('password-recovery-session')
const recoveryPending = useState<boolean>('password-recovery-pending')
const state = reactive({ password: '', confirmation: '' })
const error = ref('')
const loading = ref(false)
const passwordUpdated = ref(false)
const logoutError = ref<'retry' | 'unconfirmed' | null>(null)

async function finishSignOut() {
  if (loading.value) return
  loading.value = true
  try {
    if (logoutError.value === 'retry') {
      const { data, error: sessionError } = await $supabase.auth.getSession()
      if (sessionError) return
      if (!data.session) {
        logoutError.value = 'unconfirmed'
        return
      }
    }
    logoutError.value = null
    const { error: signOutError } = await $supabase.auth.signOut({ scope: 'local' })
    if (signOutError) logoutError.value = 'retry'
    else await navigateTo('/?password=changed')
  } catch {
    logoutError.value = 'retry'
  } finally {
    loading.value = false
  }
}

async function onSubmit() {
  if (loading.value) return
  error.value = ''
  if (state.password.length < 6 || state.password.length > 72) {
    error.value = 'Hasło musi mieć od 6 do 72 znaków.'
    return
  }
  if (state.password !== state.confirmation) {
    error.value = 'Hasła nie są takie same.'
    return
  }
  loading.value = true
  try {
    const { error: updateError } = await $supabase.auth.updateUser({ password: state.password })
    if (updateError) {
      error.value = 'Nie udało się zmienić hasła. Sprawdź wymagania hasła lub poproś o nowy link.'
      return
    }
    state.password = ''
    state.confirmation = ''
    passwordUpdated.value = true
  } catch {
    error.value = 'Nie udało się zmienić hasła. Spróbuj ponownie.'
    return
  } finally {
    loading.value = false
  }
  await finishSignOut()
}
</script>
