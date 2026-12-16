<script setup>
import { ref, watch, computed, onMounted } from 'vue';
import { useStore } from 'vuex';
import { useMapGetter } from 'dashboard/composables/store';
import { useI18n } from 'vue-i18n';
import { useAccount } from 'dashboard/composables/useAccount';
import { useAlert } from 'dashboard/composables';
import WithLabel from 'v3/components/Form/WithLabel.vue';
import Switch from 'next/switch/Switch.vue';
import NextButton from 'dashboard/components-next/button/Button.vue';
import DurationInput from 'next/input/DurationInput.vue';
import MultiSelect from 'dashboard/components-next/filter/inputs/MultiSelect.vue';
import { DURATION_UNITS } from 'dashboard/components-next/input/constants';

const { t } = useI18n();
const store = useStore();
const duration = ref(null);
const unit = ref(DURATION_UNITS.MINUTES);
const selectedInboxes = ref([]);
const ignoreWaiting = ref(false);
const unassignTeam = ref(false);
const isEnabled = ref(false);
const isSubmitting = ref(false);

const { currentAccount, updateAccount } = useAccount();
const inboxes = useMapGetter('inboxes/getInboxes');

onMounted(() => {
  if (!inboxes.value?.length) {
    store.dispatch('inboxes/get');
  }
});

const inboxOptions = computed(() =>
  inboxes.value?.length
    ? inboxes.value.map(inbox => ({
        id: inbox.id,
        name: inbox.name,
      }))
    : []
);

watch(
  [currentAccount, inboxOptions],
  () => {
    const {
      auto_unassign_after,
      auto_unassign_ignore_waiting,
      auto_unassign_team,
      auto_unassign_inbox_ids,
    } = currentAccount.value?.settings || {};

    duration.value = auto_unassign_after ?? null;
    ignoreWaiting.value = Boolean(auto_unassign_ignore_waiting);
    unassignTeam.value = Boolean(auto_unassign_team);

    const savedIds = Array.isArray(auto_unassign_inbox_ids)
      ? auto_unassign_inbox_ids.map(Number)
      : [];
    selectedInboxes.value = inboxOptions.value.filter(option =>
      savedIds.includes(Number(option.id))
    );

    if (duration.value) {
      if (duration.value % (24 * 60) === 0) {
        unit.value = DURATION_UNITS.DAYS;
      } else if (duration.value % 60 === 0) {
        unit.value = DURATION_UNITS.HOURS;
      } else {
        unit.value = DURATION_UNITS.MINUTES;
      }
      isEnabled.value = true;
    }
  },
  { deep: true, immediate: true }
);

const updateAccountSettings = async settings => {
  try {
    isSubmitting.value = true;
    await updateAccount(settings, { silent: true });
    useAlert(t('GENERAL_SETTINGS.FORM.AUTO_UNASSIGN.DURATION.API.SUCCESS'));
  } catch (error) {
    useAlert(t('GENERAL_SETTINGS.FORM.AUTO_UNASSIGN.DURATION.API.ERROR'));
  } finally {
    isSubmitting.value = false;
  }
};

const handleSubmit = async () => {
  if (!duration.value || duration.value < 5) {
    useAlert(t('GENERAL_SETTINGS.FORM.AUTO_UNASSIGN.DURATION.ERROR'));
    return Promise.resolve();
  }

  return updateAccountSettings({
    auto_unassign_after: Number(duration.value),
    auto_unassign_ignore_waiting: ignoreWaiting.value,
    auto_unassign_team: unassignTeam.value,
    auto_unassign_inbox_ids: selectedInboxes.value.map(inbox =>
      Number(inbox.id)
    ),
  });
};

const handleDisable = async () => {
  duration.value = null;
  selectedInboxes.value = [];
  ignoreWaiting.value = false;
  unassignTeam.value = false;

  return updateAccountSettings({
    auto_unassign_after: null,
    auto_unassign_ignore_waiting: false,
    auto_unassign_team: false,
    auto_unassign_inbox_ids: [],
  });
};

const toggleAutoUnassign = async () => {
  if (!isEnabled.value) handleDisable();
};
</script>

<template>
  <div
    class="flex flex-col w-full outline-1 outline outline-n-container rounded-xl bg-n-solid-2 divide-y divide-n-weak"
  >
    <div class="flex flex-col gap-2 items-start px-5 py-4">
      <div class="flex justify-between items-center w-full">
        <h3 class="text-heading-2 text-n-slate-12">
          {{ t('GENERAL_SETTINGS.FORM.AUTO_UNASSIGN.TITLE') }}
        </h3>
        <div class="flex justify-end">
          <Switch v-model="isEnabled" @change="toggleAutoUnassign" />
        </div>
      </div>
      <p class="mb-0 text-body-para text-n-slate-11">
        {{ t('GENERAL_SETTINGS.FORM.AUTO_UNASSIGN.NOTE') }}
      </p>
    </div>

    <div v-if="isEnabled" class="px-5 py-4">
      <div class="grid gap-5">
        <WithLabel
          :label="t('GENERAL_SETTINGS.FORM.AUTO_UNASSIGN.DURATION.LABEL')"
          :help-message="t('GENERAL_SETTINGS.FORM.AUTO_UNASSIGN.DURATION.HELP')"
        >
          <div class="gap-2 w-full grid grid-cols-[3fr_1fr]">
            <DurationInput
              v-model="duration"
              v-model:unit="unit"
              min="0"
              max="1438560"
              class="w-full"
            />
          </div>
        </WithLabel>
        <WithLabel
          :label="t('GENERAL_SETTINGS.FORM.AUTO_UNASSIGN.INBOXES.LABEL')"
          :help-message="t('GENERAL_SETTINGS.FORM.AUTO_UNASSIGN.INBOXES.HELP')"
        >
          <div class="flex items-center gap-2 min-h-8">
            <MultiSelect
              v-model="selectedInboxes"
              :options="inboxOptions"
            />
            <span
              v-if="!selectedInboxes.length"
              class="text-xs text-n-slate-10"
            >
              {{ t('GENERAL_SETTINGS.FORM.AUTO_UNASSIGN.INBOXES.PLACEHOLDER') }}
            </span>
          </div>
        </WithLabel>
        <WithLabel :label="t('GENERAL_SETTINGS.FORM.AUTO_UNASSIGN.PREFERENCES')">
          <div
            class="rounded-xl border border-n-weak bg-n-solid-1 w-full text-sm text-n-slate-12 divide-y divide-n-weak"
          >
            <div class="p-3 h-12 flex items-center justify-between">
              <span>
                {{
                  t('GENERAL_SETTINGS.FORM.AUTO_UNASSIGN.IGNORE_WAITING.LABEL')
                }}
              </span>
              <Switch v-model="ignoreWaiting" />
            </div>
            <div class="p-3 h-12 flex items-center justify-between">
              <span>
                {{
                  t('GENERAL_SETTINGS.FORM.AUTO_UNASSIGN.UNASSIGN_TEAM.LABEL')
                }}
              </span>
              <Switch v-model="unassignTeam" />
            </div>
          </div>
        </WithLabel>
        <div class="flex gap-2">
          <NextButton
            blue
            type="button"
            :is-loading="isSubmitting"
            :label="t('GENERAL_SETTINGS.FORM.AUTO_UNASSIGN.UPDATE_BUTTON')"
            @click="handleSubmit"
          />
        </div>
      </div>
    </div>
  </div>
</template>
