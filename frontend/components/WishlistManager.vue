<template>
  <UModal :model-value="open" @update:model-value="emit('update:open', $event)">
    <UCard>
      <template #header>
        <div class="flex items-center justify-between gap-4">
          <h2 class="text-lg font-semibold">
            {{ editingGift ? 'Edytuj prezent' : formOpen ? 'Dodaj prezent' : 'Lista życzeń' }}
          </h2>
          <button type="button" aria-label="Zamknij" @click="emit('update:open', false)">
            Zamknij
          </button>
        </div>
      </template>

      <p class="mb-4 text-sm text-gray-600">
        Lista jest widoczna dla osoby, która Cię wylosowała.
      </p>

      <p v-if="loading" role="status">
        Ładowanie listy życzeń…
      </p>
      <div v-else-if="formOpen" class="space-y-3">
        <p v-if="error" class="text-red-600" role="alert">
          {{ error }}
        </p>
        <WishlistGiftForm
          :key="editingGift?.id ?? 'new-gift'"
          :gift="editingGift"
          :saving="saving"
          @save="saveGift"
          @cancel="closeForm"
        />
      </div>
      <div v-else-if="error" class="space-y-2">
        <p class="text-red-600" role="alert">
          {{ error }}
        </p>
        <UButton variant="outline" @click="loadWishlist">
          Spróbuj ponownie
        </UButton>
      </div>
      <div v-else-if="!wishlist?.exists" class="space-y-3">
        <p>Ta lista życzeń już nie istnieje.</p>
        <UButton variant="outline" @click="emit('update:open', false)">
          Zamknij
        </UButton>
      </div>
      <div v-else-if="wishlist" class="space-y-4">
        <p v-if="wishlist.gifts.length === 0">
          Lista jest pusta.
        </p>
        <article
          v-for="gift in wishlist.gifts"
          :key="gift.id"
          class="space-y-2 rounded border p-3"
        >
          <h3 class="font-semibold">
            {{ gift.name }}
          </h3>
          <p v-if="gift.description" class="whitespace-pre-wrap">
            {{ gift.description }}
          </p>
          <ul v-if="gift.links.length" class="list-inside list-disc">
            <li v-for="link in gift.links" :key="link">
              <a :href="link" target="_blank" rel="noopener noreferrer" class="break-all underline">
                {{ link }}
              </a>
            </li>
          </ul>
          <div class="flex flex-wrap gap-2">
            <UButton variant="outline" @click="editGift(gift)">
              Edytuj
            </UButton>
            <UButton color="red" variant="ghost" @click="confirmGiftDelete = gift.id">
              Usuń
            </UButton>
          </div>
          <div v-if="confirmGiftDelete === gift.id" class="space-y-2" role="alertdialog">
            <p>Czy na pewno usunąć ten prezent?</p>
            <div class="flex gap-2">
              <UButton color="red" :loading="saving" @click="deleteGift(gift.id)">
                Usuń prezent
              </UButton>
              <UButton variant="outline" @click="confirmGiftDelete = null">
                Anuluj
              </UButton>
            </div>
          </div>
        </article>

        <p v-if="error" class="text-red-600" role="alert">
          {{ error }}
        </p>
        <div v-if="confirmListDelete" class="space-y-2" role="alertdialog">
          <p>Czy na pewno usunąć całą listę życzeń?</p>
          <div class="flex gap-2">
            <UButton color="red" :loading="saving" @click="deleteWishlist">
              Potwierdź usunięcie
            </UButton>
            <UButton variant="outline" @click="confirmListDelete = false">
              Anuluj
            </UButton>
          </div>
        </div>
        <div class="flex flex-wrap gap-2">
          <UButton :disabled="wishlist.gifts.length >= 50" @click="startAdd">
            Dodaj prezent
          </UButton>
          <UButton color="red" variant="ghost" @click="confirmListDelete = true">
            Usuń całą listę
          </UButton>
          <UButton variant="outline" @click="emit('update:open', false)">
            Zamknij
          </UButton>
        </div>
        <p v-if="wishlist.gifts.length >= 50" class="text-sm text-gray-500">
          Lista może zawierać maksymalnie 50 prezentów.
        </p>
      </div>
    </UCard>
  </UModal>
</template>

<script setup lang="ts">
import { ref, watch } from 'vue'
import { apiErrorDetail, useApi } from '~/composables/useApi'
import type {
  Wishlist,
  WishlistGift,
  WishlistGiftInput,
  WishlistMutationResponse
} from '~/types/wishlist'

const props = defineProps<{ open: boolean }>()
const emit = defineEmits<{
  'update:open': [open: boolean]
  'wishlist-updated': []
  notification: [status: WishlistMutationResponse['notification']]
}>()

const api = useApi()
const wishlist = ref<Wishlist | null>(null)
const loading = ref(false)
const saving = ref(false)
const formOpen = ref(false)
const editingGift = ref<WishlistGift | null>(null)
const confirmGiftDelete = ref<string | null>(null)
const confirmListDelete = ref(false)
const error = ref('')

watch(
  () => props.open,
  (isOpen) => {
    if (isOpen) void loadWishlist()
  }
)

async function loadWishlist() {
  loading.value = true
  error.value = ''
  try {
    wishlist.value = await api<Wishlist>('/wishlist/me')
  } catch {
    error.value = 'Nie udało się wczytać listy życzeń. Spróbuj ponownie.'
  } finally {
    loading.value = false
  }
}

function startAdd() {
  editingGift.value = null
  formOpen.value = true
  error.value = ''
}

function editGift(gift: WishlistGift) {
  editingGift.value = gift
  formOpen.value = true
  error.value = ''
}

function closeForm() {
  formOpen.value = false
  editingGift.value = null
}

function mutationError(e: unknown) {
  if (apiErrorDetail(e) === 'gift_limit_reached') {
    return 'Lista może zawierać maksymalnie 50 prezentów.'
  }
  return 'Nie udało się zapisać zmian. Spróbuj ponownie.'
}

async function mutate(action: () => Promise<WishlistMutationResponse>) {
  saving.value = true
  error.value = ''
  try {
    const result = await action()
    emit('notification', result.notification)
    emit('wishlist-updated')
    await loadWishlist()
    return true
  } catch (e) {
    error.value = mutationError(e)
    return false
  } finally {
    saving.value = false
  }
}

async function saveGift(gift: WishlistGiftInput) {
  const currentGift = editingGift.value
  const succeeded = currentGift
    ? await mutate(() => api<WishlistMutationResponse>(`/wishlist/me/gifts/${currentGift.id}`, {
        method: 'PATCH',
        body: gift
      }))
    : await mutate(() => api<WishlistMutationResponse>('/wishlist/me/gifts', {
        method: 'POST',
        body: gift
      }))
  if (succeeded) closeForm()
}

async function deleteGift(giftId: string) {
  const succeeded = await mutate(() => api<WishlistMutationResponse>(
    `/wishlist/me/gifts/${giftId}`,
    { method: 'DELETE' }
  ))
  if (succeeded) confirmGiftDelete.value = null
}

async function deleteWishlist() {
  const succeeded = await mutate(() => api<WishlistMutationResponse>(
    '/wishlist/me',
    { method: 'DELETE' }
  ))
  if (succeeded) {
    confirmListDelete.value = false
    emit('update:open', false)
  }
}
</script>
