<template>
  <section class="space-y-2" aria-label="Lista życzeń">
    <div class="flex flex-wrap gap-2">
      <UButton :loading="working || ownerLoading" :disabled="ownerLoading" @click="openOwnerWishlist">
        {{ ownerLoading && !ownerWishlist ? 'Ładowanie listy życzeń…' : ownerWishlist?.exists ? 'Otwórz listę życzeń' : ownerError ? 'Ponów próbę' : 'Utwórz listę życzeń' }}
      </UButton>
      <UButton v-if="canViewRecipient" variant="outline" @click="recipientOpen = true">
        Zobacz listę życzeń
      </UButton>
    </div>

    <p v-if="message" role="status">
      {{ message }}
    </p>
    <p v-if="ownerError" class="text-red-600" role="alert">
      {{ ownerError }}
    </p>

    <WishlistManager
      :open="ownerOpen"
      @update:open="ownerOpen = $event"
      @wishlist-updated="loadOwnerWishlist"
      @notification="showNotification"
    />
    <WishlistViewer v-model:open="recipientOpen" />
  </section>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { apiErrorDetail, useApi } from '~/composables/useApi'
import type { Wishlist, WishlistMutationResponse } from '~/types/wishlist'

defineProps<{ canViewRecipient: boolean }>()

const api = useApi()
const ownerWishlist = ref<Wishlist | null>(null)
const ownerLoading = ref(true)
const ownerError = ref('')
const ownerOpen = ref(false)
const recipientOpen = ref(false)
const working = ref(false)
const message = ref('')

onMounted(() => {
  void loadOwnerWishlist()
})

async function loadOwnerWishlist() {
  ownerLoading.value = true
  ownerError.value = ''
  try {
    ownerWishlist.value = await api<Wishlist>('/wishlist/me')
  } catch {
    ownerError.value = 'Nie udało się wczytać listy życzeń.'
  } finally {
    ownerLoading.value = false
  }
}

function showNotification(notification: WishlistMutationResponse['notification']) {
  if (notification === 'sent') {
    message.value = 'Zmiany zapisano i wysłano powiadomienie.'
  } else if (notification === 'failed') {
    message.value = 'Zmiany zapisano, ale nie udało się powiadomić osoby, która Cię wylosowała.'
  } else {
    message.value = 'Zmiany zapisano.'
  }
}

async function openOwnerWishlist() {
  message.value = ''
  if (ownerError.value || ownerWishlist.value === null) {
    await loadOwnerWishlist()
    if (ownerError.value || ownerWishlist.value === null) return
  }
  if (ownerWishlist.value.exists) {
    ownerOpen.value = true
    return
  }

  working.value = true
  try {
    const result = await api<WishlistMutationResponse>('/wishlist/me', { method: 'POST' })
    showNotification(result.notification)
    await loadOwnerWishlist()
    if (ownerWishlist.value?.exists) ownerOpen.value = true
  } catch (e) {
    if (apiErrorDetail(e) === 'wishlist_exists') {
      await loadOwnerWishlist()
      if (ownerWishlist.value?.exists) ownerOpen.value = true
    } else {
      ownerError.value = 'Nie udało się utworzyć listy życzeń. Spróbuj ponownie.'
    }
  } finally {
    working.value = false
  }
}
</script>
