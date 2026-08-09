<script setup lang="ts">
import { type } from '@tauri-apps/plugin-os'
import pkg from '~/../package.json'

onBeforeMount(async () => {
  if (type() === 'android') return
  const { getCurrentWindow } = await import('@tauri-apps/api/window')
  await getCurrentWindow().setTitle(`Easytier GUI: v${pkg.version}`)
})
</script>

<template>
  <Toast position="bottom-right" />
  <RouterView />
</template>
