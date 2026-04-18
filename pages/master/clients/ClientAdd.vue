<script setup>
import { ref } from 'vue'

const selectedSector = ref();
const sector = ref([
    { id: '1', name: 'Banking' },
    { id: '2', name: 'Government' },
    { id: '3', name: 'Healthcare' },
    { id: '4', name: 'School' }
]);

import { useConfirm } from "primevue/useconfirm";
import { useToast } from "primevue/usetoast";

const confirm = useConfirm();
const toast = useToast();

const submitConfirm = () => {
    confirm.require({
        message: 'Are you sure you want to proceed?',
        header: 'Confirmation',
        icon: 'pi pi-exclamation-triangle',
        accept: () => {
            
            toast.add({ severity: 'success', summary: 'Confirmed', detail: 'New Client Added', life: 3000 });
            navigateTo('/master/clients/ClientList');
        },
        reject: () => {
            toast.add({ severity: 'error', summary: 'Rejected', detail: 'You have rejected', life: 3000 });
        }
    });
};

</script>

<template>
    <div class="col-12">
        <div class="card">
            <h5 class="mb-4">Add New Client</h5>
            <div class="grid">
                <div class="col-12 md:col-6">
                    <Fieldset class="mb-4">
                        <template #legend>
                            <div class="flex align-items-center text-primary">
                                <span class="pi pi-building mr-2"></span>
                                <span class="font-bold text-lg">Profile Information</span>
                            </div>
                        </template>
                        <div class="p-fluid">
                            <div class="field p-fluid">
                                <label for="company_name">Company Name</label>
                                <InputText id="company_name" type="text" />
                                <!-- <small>Enter your username to reset your password.</small> -->
                            </div>
                            <div class="field p-fluid">
                                <label for="sector">Sector</label>
                                <Dropdown v-model="selectedSector" :options="sector" optionLabel="name"
                                    placeholder="Select a Sector" />
                                <!-- <small>Enter your username to reset your password.</small> -->
                            </div>
                            <div class="field p-fluid">
                                <label for="address">Address</label>
                                <InputText id="address" type="text" />
                                <!-- <small>Enter your username to reset your password.</small> -->
                            </div>
                            <div class="field p-fluid">
                                <label for="phone">Phone Number</label>
                                <InputText id="phone" type="text" />
                                <!-- <small>Enter your username to reset your password.</small> -->
                            </div>
                            <div class="field p-fluid">
                                <label for="email">Email</label>
                                <InputText id="email" type="text" />
                                <!-- <small>Enter your username to reset your password.</small> -->
                            </div>
                            <div class="field p-fluid">
                                <label for="website">Website</label>
                                <InputText id="website" type="text" />
                                <!-- <small>Enter your username to reset your password.</small> -->
                            </div>
                        </div>
                    </Fieldset>
                    <Fieldset>
                        <template #legend>
                            <div class="flex align-items-center text-primary">
                                <span class="pi pi-user mr-2"></span>
                                <span class="font-bold text-lg">Contact Person</span>
                            </div>
                        </template>
                        <div class="flex flex-column gap-1">
                            <div class="field p-fluid">
                                <label for="person_name">Name</label>
                                <InputText id="person_name" type="text" />
                                <!-- <small>Enter your username to reset your password.</small> -->
                            </div>
                            <div class="field p-fluid">
                                <label for="position">Position</label>
                                <InputText id="position" type="text" />
                                <!-- <small>Enter your username to reset your password.</small> -->
                            </div>
                            <div class="field p-fluid">
                                <label for="person_phone">Phone Number</label>
                                <InputText id="person_phone" type="text" />
                                <!-- <small>Enter your username to reset your password.</small> -->
                            </div>
                            <div class="field p-fluid">
                                <label for="person_email">Email</label>
                                <InputText id="person_email" type="text" />
                                <!-- <small>Enter your username to reset your password.</small> -->
                            </div>
                        </div>
                    </Fieldset>
                </div>
                <div class="mb-4 col-12 md:col-6">
                    <Fieldset>
                        <template #legend>
                            <div class="flex align-items-center text-primary">
                                <span class="pi pi-file mr-2"></span>
                                <span class="font-bold text-lg">Documents</span>
                            </div>
                        </template>
                        <div class="flex flex-column gap-1">
                            <div class="field p-fluid">
                                <label for="others">NPWP</label>
                                <FileUpload name="demo[]" url="./upload.php" @upload="onAdvancedUpload($event)" :auto="true"
                                    :showCancelButton="false" :showUploadButton="false" :multiple="true" accept=""
                                    :maxFileSize="1000000">
                                    <template #empty>
                                        <p>Drag and drop files to here to upload.</p>
                                    </template>
                                </FileUpload>
                                <!-- <small>Enter your username to reset your password.</small> -->
                            </div>
                            <div class="field p-fluid">
                                <label for="others">Company Profile</label>
                                <FileUpload name="demo[]" url="./upload.php" @upload="onAdvancedUpload($event)" :auto="true"
                                    :showCancelButton="false" :showUploadButton="false" :multiple="true" accept=""
                                    :maxFileSize="1000000">
                                    <template #empty>
                                        <p>Drag and drop files to here to upload.</p>
                                    </template>
                                </FileUpload>
                                <!-- <small>Enter your username to reset your password.</small> -->
                            </div>
                            <div class="field p-fluid">
                                <label for="others">Others</label>
                                <FileUpload name="demo[]" url="./upload.php" @upload="onAdvancedUpload($event)" :auto="true"
                                    :showCancelButton="false" :showUploadButton="false" :multiple="true" accept=""
                                    :maxFileSize="1000000">
                                    <template #empty>
                                        <p class="text-center">Drag and drop files to here to upload.</p>
                                    </template>
                                </FileUpload>
                                <!-- <small>Enter your username to reset your password.</small> -->
                            </div>
                        </div>
                    </Fieldset>
                </div>
            </div>
            <div class="flex justify-content-end">
                <nuxt-link to="/master/clients/ClientList">
                    <Button label="Cancel" icon="pi pi-times" class="p-button-danger mr-3" />
                </nuxt-link>
                <Button label="Submit" icon="pi pi-plus" class="p-button-info mr-2" @click="submitConfirm" />
            </div>
        </div>
    </div>

    <!-- <Toast /> -->
    <ConfirmDialog></ConfirmDialog>
</template>