<template>
  <UModal :model-value="open" @update:model-value="emit('update:open', $event)">
    <UCard>
      <template #header>
        <div class="flex items-center justify-between gap-4">
          <h2 class="text-lg font-semibold">
            Lista życzeń wylosowanej osoby
          </h2>
          <button type="button" aria-label="Zamknij" @click="emit('update:open', false)">
            Zamknij
          </button>
        </div>
      </template>

      <p v-if="loading" role="status">
        Ładowanie listy życzeń…
      </p>
      <div v-else-if="error" class="space-y-2">
        <p class="text-red-600" role="alert">
          {{ error }}
        </p>
        <UButton variant="outline" @click="loadWishlist">
          Spróbuj ponownie
        </UButton>
      </div>
      <p v-else-if="!wishlist?.exists">
        Ta osoba nie utworzyła jeszcze listy życzeń.
      </p>
      <div v-else-if="wishlist.gifts.length === 0">
        Lista życzeń jest pusta.
      </div>
      <div v-else class="space-y-4">
        <article v-for="gift in wishlist.gifts" :key="gift.id" class="space-y-2 rounded border p-3">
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
        </article>
      </div>
    </UCard>
  </UModal>
</template>

<script setup lang="ts">
import { ref, watch } from 'vue'
import { useApi } from '~/composables/useApi'
import type { Wishlist } from '~/types/wishlist'

const props = defineProps<{ open: boolean }>()
const emit = defineEmits<{ 'update:open': [open: boolean] }>()
const api = useApi()
const wishlist = ref<Wishlist | null>(null)
const loading = ref(false)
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
    wishlist.value = await api<Wishlist>('/wishlist/recipient')
  } catch {
    error.value = 'Nie udało się wczytać listy życzeń. Spróbuj ponownie.'
  } finally {
    loading.value = false
  }
}
</script>
