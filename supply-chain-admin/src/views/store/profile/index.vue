<template>
  <div class="store-profile">
    <PageHeader title="门店资料" description="维护本店名称、联系人与地址，采购、配送与单据打印都会引用这里的信息" />

    <ContentCard v-loading="loading">
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px" class="profile-form">
        <el-form-item label="门店编码">
          <el-input :model-value="profile.storeCode" disabled />
        </el-form-item>
        <el-form-item label="门店名称" prop="storeName">
          <el-input v-model="form.storeName" maxlength="100" show-word-limit placeholder="请输入门店名称" />
        </el-form-item>
        <el-form-item label="联系人">
          <el-input v-model="form.contactName" maxlength="50" placeholder="请输入联系人姓名" />
        </el-form-item>
        <el-form-item label="联系电话">
          <el-input v-model="form.contactPhone" maxlength="20" placeholder="请输入联系电话" />
        </el-form-item>
        <el-form-item label="地址">
          <el-input v-model="form.address" maxlength="200" placeholder="请输入门店地址" />
        </el-form-item>
        <el-form-item label="状态">
          <el-tag :type="profile.status === '0' ? 'success' : 'info'" effect="plain">
            {{ profile.status === '0' ? '营业中' : '已停用' }}
          </el-tag>
        </el-form-item>
        <el-form-item label="备注">
          <el-input v-model="form.remark" type="textarea" :rows="3" maxlength="500" show-word-limit placeholder="可选" />
        </el-form-item>
        <el-form-item>
          <el-button v-permission="'store:profile:edit'" type="primary" :loading="submitting" @click="save">保存</el-button>
        </el-form-item>
      </el-form>
    </ContentCard>
  </div>
</template>

<script setup lang="ts">
import { reactive, ref, onMounted } from 'vue'
import { ElMessage, FormInstance, FormRules } from 'element-plus'
import { storeProfileApi } from '@/api'
import PageHeader from '@/components/PageHeader.vue'
import ContentCard from '@/components/ContentCard.vue'

interface StoreProfile {
  id?: number
  storeCode?: string
  storeName?: string
  address?: string
  contactName?: string
  contactPhone?: string
  status?: string
  remark?: string
}

const loading = ref(false)
const submitting = ref(false)
const formRef = ref<FormInstance>()
const profile = reactive<StoreProfile>({})

const form = reactive({
  storeName: '',
  contactName: '',
  contactPhone: '',
  address: '',
  remark: '',
})

const rules: FormRules = {
  storeName: [{ required: true, message: '请输入门店名称', trigger: 'blur' }],
}

async function load() {
  loading.value = true
  try {
    const data = (await storeProfileApi.getProfile()) as StoreProfile
    profile.storeCode = data.storeCode
    profile.status = data.status
    form.storeName = data.storeName ?? ''
    form.contactName = data.contactName ?? ''
    form.contactPhone = data.contactPhone ?? ''
    form.address = data.address ?? ''
    form.remark = data.remark ?? ''
  } finally {
    loading.value = false
  }
}

async function save() {
  const valid = await formRef.value?.validate().catch(() => false)
  if (!valid) {
    return
  }
  submitting.value = true
  try {
    await storeProfileApi.updateProfile({ ...form })
    ElMessage.success('门店资料已保存')
    await load()
  } finally {
    submitting.value = false
  }
}

onMounted(load)
</script>

<style scoped lang="scss">
.profile-form {
  max-width: 560px;
}
</style>
