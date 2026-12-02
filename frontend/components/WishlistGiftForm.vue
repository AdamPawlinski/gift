<template>
  <form class="space-y-4" @submit.prevent="submit">
    <label class="block space-y-1">
      <span class="font-medium">Nazwa prezentu</span>
      <input
        v-model="name"
        class="w-full rounded border px-3 py-2"
        maxlength="100"
        aria-label="Nazwa prezentu"
      >
      <span class="text-sm text-gray-500">{{ nameCharacters }}/50</span>
    </label>

    <label class="block space-y-1">
      <span class="font-medium">Opis (opcjonalnie)</span>
      <textarea
        v-model="description"
        class="w-full rounded border px-3 py-2"
        maxlength="1000"
        rows="3"
        aria-label="Opis"
      />
      <span class="text-sm text-gray-500">{{ descriptionCharacters }}/500</span>
    </label>

    <fieldset class="space-y-2">
      <legend class="font-medium">Linki (opcjonalnie)</legend>
      <div v-for="(_, index) in links" :key="index" class="flex gap-2">
        <input
          v-model="links[index]"
          class="min-w-0 flex-1 rounded border px-3 py-2"
          type="text"
          inputmode="url"
          maxlength="4096"
          :aria-label="`Link ${index + 1}`"
        >
        <button
          class="rounded border px-3 py-2"
          type="button"
          :aria-label="`Usuń link ${index + 1}`"
          @click="removeLink(index)"
        >
          Usuń
        </button>
      </div>
      <p v-if="links.length === 0" class="text-sm text-gray-500">
        Nie dodano linków
      </p>
      <button
        class="rounded border px-3 py-2"
        type="button"
        :disabled="links.length >= 10"
        @click="links.push('')"
      >
        Dodaj link ({{ links.length }}/10)
      </button>
    </fieldset>

    <p v-if="error" class="text-sm text-red-600" role="alert">
      {{ error }}
    </p>

    <div class="flex flex-wrap gap-2">
      <button class="rounded bg-primary-500 px-4 py-2 text-white" type="submit" :disabled="saving">
        {{ saving ? 'Zapisywanie…' : 'Zapisz' }}
      </button>
      <button class="rounded border px-4 py-2" type="button" :disabled="saving" @click="emit('cancel')">
        Anuluj
      </button>
    </div>
  </form>
</template>

<script setup lang="ts">
import { computed, ref, watch } from 'vue'
import type { WishlistGift, WishlistGiftInput } from '~/types/wishlist'
import { validateWishlistGiftInput } from '~/utils/wishlistValidation'

const props = defineProps<{
  gift: WishlistGift | null
  saving: boolean
}>()

const emit = defineEmits<{
  save: [gift: WishlistGiftInput]
  cancel: []
}>()

const name = ref('')
const description = ref('')
const links = ref<string[]>([])
const error = ref('')
const nameCharacters = computed(() => Array.from(name.value).length)
const descriptionCharacters = computed(() => Array.from(description.value).length)

watch(
  () => props.gift,
  (gift) => {
    name.value = gift?.name ?? ''
    description.value = gift?.description ?? ''
    links.value = [...(gift?.links ?? [])]
    error.value = ''
  },
  { immediate: true }
)

function removeLink(index: number) {
  links.value.splice(index, 1)
}

function submit() {
  const result = validateWishlistGiftInput(name.value, description.value, links.value)
  if (!result.valid) {
    error.value = result.error
    return
  }

  error.value = ''
  emit('save', result.value)
}
</script>
