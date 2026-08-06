<script setup>
import BaseHeatmapContainer from './BaseHeatmapContainer.vue';
</script>

<template>
  <BaseHeatmapContainer
    metric="conversations_count"
    :title="$t('OVERVIEW_REPORTS.CONVERSATION_HEATMAP.HEADER')"
    download-title="conversation_heatmap"
    store-getter="getAccountConversationHeatmapData"
    store-action="fetchAccountConversationHeatmap"
    download-action="downloadAccountConversationHeatmap"
    ui-flag-key="isFetchingAccountConversationsHeatmap"
  />
</template>
