<template>
  <UForm :state="state" class="space-y-4" @submit="onSubmit">
    <h1 class="text-xl font-bold">
      Resetowanie hasła
    </h1>
    <UFormGroup label="Adres e-mail" name="email">
      <UInput v-model="state.email" type="email" autocomplete="email" required />
    </UFormGroup>
    <p v-if="sent" role="status">
      Jeśli konto istnieje, wyślemy na ten adres wiadomość z linkiem do zmiany hasła.
    </p>
    <p v-if="error" role="alert" class="text-red-500 text-sm">
      Nie udało się wysłać prośby. Spróbuj ponownie później.
    </p>
    <div class="flex gap-2">
      <UButton type="submit" :loading="loading" :disabled="loading">
        Wyślij link
      </UButton>
      <UButton variant="link" to="/">
        Wróć do logowania
      </UButton>
    </div>
  </UForm>
</template>

<script setup lang="ts">
definePageMeta({ alias: ['/przypomnij-haslo'] })

const { $supabase } = useNuxtApp()
const state = reactive({ email: '' })
const sent = ref(false)
const error = ref(false)
const loading = ref(false)

async function onSubmit() {
  if (loading.value) return
  sent.value = false
  error.value = false
  loading.value = true
  try {
    const { error: requestError } = await $supabase.auth.resetPasswordForEmail(state.email.trim(), {
      redirectTo: new URL('/reset-password', window.location.origin).href
    })
    if (requestError) error.value = true
    else sent.value = true
  } catch {
    error.value = true
  } finally {
    loading.value = false
  }
}
</script>
