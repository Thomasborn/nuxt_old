<script setup>
// import { ProductService } from '@/service/ProductService';
import { ClientService } from '@/service/ClientService';
import { FilterMatchMode } from 'primevue/api';
import { useToast } from 'primevue/usetoast';
import { onMounted, ref } from 'vue';

import useapiClient from '../../../plugins/Service';
  
  const api = useapiClient();

const toast = useToast();
const fileUpload = ref(null);
const selectedFile = ref(null);
const clients = ref(null);

const deleteClientDialog = ref(false);
const deleteClientsDialog = ref(false);

const client = ref({});

const selectedClients = ref(null);

  const fetchData = async () => {
    try {
      const response = await api.get('/clients');
    //   ClientService.getClients().then((data) => (response.data.data));
            clients.value = response.data.data;
      console.log('Data fetched:', ClientService.value);
    } catch (error) {
      console.error('Error fetching clients:', error);
    }
  };
  const handleFileChange = (event) => {
  // Store the selected file
  selectedFile.value = event.target.files[0];

  // Check if a file is selected, and if so, trigger the upload immediately
  if (selectedFile.value) {
    uploadFile();
  }
};

const uploadFile = async () => {
  if (!selectedFile.value) {
    console.error('No file selected.');
    return;
  }
 
  const formData = new FormData();
  formData.append('file', selectedFile.value);

  try {
    const response = await api.post('/upload-client-data', formData);
    console.log('File uploaded successfully:', response.data);
    // Handle success
  } catch (error) {
    console.error('Error uploading file:', error);
    // Handle error
  }
};
  const handleFileUpload= (event)=> {
    const file = event.files[0];
    const formData = new FormData();
    formData.append('file', file);
    console.log(file);
    if (file.type === 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet') {
    // Use Axios or your preferred HTTP library to send the file to your API
    api.post('/upload-client-data', formData)
    .then((response) => {
        console.log('File uploaded successfully:', response.data);
        // Handle success
      })
      .catch((error) => {
        console.error('Error uploading file:', error);
        // Handle error
      });
    }
    else {
    // Handle cases where the uploaded file is not XLSX.
    console.error('Invalid file type. Please upload an XLSX file.');
  }
  }


const dt = ref(null);
const filters = ref({
    global: { value: null, matchMode: FilterMatchMode.CONTAINS }
});

onMounted(() => {
fetchData();
   
});

const confirmDeleteClient = (clientData) => {
    console.log(clientData)
    client.value = clientData;
    deleteClientDialog.value = true;
};

const deleteClient = () => {
    const clientId = client.value.id;
    console.log(clientId)
    api.delete(`/clients/${clientId}`) // Replace with your API endpoint
        .then(() => {
            // Remove the deleted client from the clients array
            clients.value = clients.value.filter((val) => val.id !== clientId);
            deleteClientDialog.value = false;
            client.value = {};
            toast.add({
                severity: 'success',
                summary: 'Successful',
                detail: 'Client Deleted',
                life: 3000
            });
        })
        .catch((error) => {
            console.error('Error deleting client:', error);
            // Handle any errors here
        });
};

const exportCSV = () => {
    dt.value.exportCSV();
};

const confirmDeleteSelected = () => {
    deleteClientsDialog.value = true;
};

const deleteSelectedClients = () => {
    const selectedClientIds = selectedClients.value.map((client) => client.id);

// Create an array of promises for deleting each selected client
const deletePromises = selectedClientIds.map((clientId) => {
    return api.delete(`/clients/${clientId}`)
        .then(() => {
            // Filter out the deleted client from the clients array
            clients.value = clients.value.filter((val) => val.id !== clientId);
        })
        .catch((error) => {
            console.error('Error deleting client:', error);
            // Handle any errors here
        });
}); Promise.all(deletePromises)
        .then(() => {
            deleteClientsDialog.value = false;
            selectedClients.value = [];
            toast.add({
                severity: 'success',
                summary: 'Successful',
                detail: 'Clients Deleted',
                life: 3000
            });
        });
};

</script>

<template>
    <div class="grid">
        <div class="col-12">
            <div class="card">
                <Toast />
                <Toolbar class="mb-4">
                    <template v-slot:start>
                        <div class="my-2">
                            <nuxt-link to="/master/clients/ClientAdd">
                                <Button label="New" icon="pi pi-plus" class="p-button-success mr-2" />
                            </nuxt-link>
                            <Button label="Delete" icon="pi pi-trash" class="p-button-danger" @click="confirmDeleteSelected"
                                :disabled="!selectedClients || !selectedClients.length" />
                        </div>
                    </template>

                    <template v-slot:end>
                        <FileUpload ref="fileUpload" mode="basic" accept=".xlsx" :maxFileSize="1000000" label="Import" chooseLabel="Import"
                            class="mr-2 inline-block"  @change="handleFileChange" />
                        <Button label="Export" icon="pi pi-upload" class="p-button-help" @click="exportCSV($event)" />
                    </template>
                </Toolbar>

                <DataTable ref="dt" v-model:selection="selectedClients" :value="clients" dataKey="id" :paginator="true"
                    :rows="10" :filters="filters"
                    paginatorTemplate="FirstPageLink PrevPageLink PageLinks NextPageLink LastPageLink CurrentPageReport RowsPerPageDropdown"
                    :rowsPerPageOptions="[5, 10, 25]"
                    currentPageReportTemplate="Showing {first} to {last} of {totalRecords} clients"
                    responsiveLayout="scroll">
                    <template #header>
                        <div class="flex flex-column md:flex-row md:justify-content-between md:align-items-center">
                            <h5 class="m-0">Client List</h5>
                            <div class="flex flex-column md:flex-row md:align-items-center md:gap-2">
                                <span class="block mt-2 md:mt-0 p-input-icon-left">
                                    <i class="pi pi-search" />
                                    <InputText v-model="filters['global'].value" placeholder="Search..." />
                                </span>
                            </div>
                        </div>
                    </template>

                    <Column selectionMode="multiple" headerStyle="width: 3rem"></Column>
                    <Column field="id" header="ID" :sortable="true" headerStyle="width:14%; min-width:8rem;">
                        <template #body="slotProps">
                            <span class="p-column-title">ID</span>
                            {{ slotProps.data.id }}
                        </template>
                    </Column>
                    <Column field="company_name" header="Comp Name" :sortable="true"
                        headerStyle="width:14%; min-width:12rem;">
                        <template #body="slotProps">
                            <span class="p-column-title">Comp Name</span>
                            {{ slotProps.data.company_name }}
                        </template>
                    </Column>
                    <Column field="sector.name" header="Sector" :sortable="true" headerStyle="width:14%; min-width:8rem;">
                        <template #body="slotProps">
                            <span class="p-column-title">Sector</span>
                            {{ slotProps.data.sector.sector }}
                        </template>
                    </Column>
                    <Column field="address" header="Address" :sortable="true" headerStyle="width:14%; min-width:12rem;">
                        <template #body="slotProps">
                            <span class="p-column-title">Address</span>
                            {{ slotProps.data.address }}
                        </template>
                    </Column>
                    <Column field="phone" header="Phone" :sortable="true" headerStyle="width:14%; min-width:10rem;">
                        <template #body="slotProps">
                            <span class="p-column-title">Phone</span>
                            {{ slotProps.data.phone }}
                        </template>
                    </Column>
                    <Column field="email" header="Email" :sortable="true" headerStyle="width:14%; min-width:10rem;">
                        <template #body="slotProps">
                            <span class="p-column-title">Email</span>
                            {{ slotProps.data.email }}
                        </template>
                    </Column>
                    <Column field="website" header="Website" :sortable="true" headerStyle="width:14%; min-width:12rem;">
                        <template #body="slotProps">
                            <span class="p-column-title">Website</span>
                            {{ slotProps.data.website }}
                        </template>
                    </Column>
                    <Column headerStyle="min-width:10rem;">
                        <template #body="slotProps">
                            <Button icon="pi pi-pencil" class="p-button-rounded p-button-success mr-2"
                                @click="editProduct(slotProps.data)" />
                            <Button icon="pi pi-trash" class="p-button-rounded p-button-warning mt-2"
                                @click="confirmDeleteClient(slotProps.data)" />
                        </template>
                    </Column>
                </DataTable>

                <!-- <Dialog v-model:visible="productDialog" :style="{ width: '450px' }" header="Product Details" :modal="true"
                    class="p-fluid">
                    <img v-if="product.image" :src="'/demo/images/product/' + product.image" :alt="product.image"
                        width="150" class="mt-0 mx-auto mb-5 block shadow-2" />
                    <div class="field">
                        <label for="name">Name</label>
                        <InputText id="name" v-model.trim="product.name" required="true" autofocus
                            :class="{ 'p-invalid': submitted && !product.name }" />
                        <small v-if="submitted && !product.name" class="p-invalid">Name is required.</small>
                    </div>
                    <div class="field">
                        <label for="description">Description</label>
                        <Textarea id="description" v-model="product.description" required="true" rows="3" cols="20" />
                    </div>

                    <div class="field">
                        <label for="inventoryStatus" class="mb-3">Inventory Status</label>
                        <Dropdown id="inventoryStatus" v-model="product.inventoryStatus" :options="statuses"
                            optionLabel="label" placeholder="Select a Status">
                            <template #value="slotProps">
                                <div v-if="slotProps.value && slotProps.value.value">
                                    <span :class="'product-badge status-' + slotProps.value.value">{{ slotProps.value.label
                                    }}</span>
                                </div>
                                <div v-else-if="slotProps.value && !slotProps.value.value">
                                    <span :class="'product-badge status-' + slotProps.value.toLowerCase()">{{
                                        slotProps.value }}</span>
                                </div>
                                <span v-else>
                                    {{ slotProps.placeholder }}
                                </span>
                            </template>
                        </Dropdown>
                    </div>

                    <div class="field">
                        <label class="mb-3">Category</label>
                        <div class="formgrid grid">
                            <div class="field-radiobutton col-6">
                                <RadioButton id="category1" v-model="product.category" name="category"
                                    value="Accessories" />
                                <label for="category1">Accessories</label>
                            </div>
                            <div class="field-radiobutton col-6">
                                <RadioButton id="category2" v-model="product.category" name="category" value="Clothing" />
                                <label for="category2">Clothing</label>
                            </div>
                            <div class="field-radiobutton col-6">
                                <RadioButton id="category3" v-model="product.category" name="category"
                                    value="Electronics" />
                                <label for="category3">Electronics</label>
                            </div>
                            <div class="field-radiobutton col-6">
                                <RadioButton id="category4" v-model="product.category" name="category" value="Fitness" />
                                <label for="category4">Fitness</label>
                            </div>
                        </div>
                    </div>

                    <div class="formgrid grid">
                        <div class="field col">
                            <label for="price">Price</label>
                            <InputNumber id="price" v-model="product.price" mode="currency" currency="USD" locale="en-US"
                                :class="{ 'p-invalid': submitted && !product.price }" :required="true" />
                            <small v-if="submitted && !product.price" class="p-invalid">Price is required.</small>
                        </div>
                        <div class="field col">
                            <label for="quantity">Quantity</label>
                            <InputNumber id="quantity" v-model="product.quantity" integeronly />
                        </div>
                    </div>
                    <template #footer>
                        <Button label="Cancel" icon="pi pi-times" class="p-button-text" @click="hideDialog" />
                        <Button label="Save" icon="pi pi-check" class="p-button-text" @click="saveProduct" />
                    </template>
                </Dialog> -->

                <Dialog v-model:visible="deleteClientDialog" :style="{ width: '450px' }" header="Confirm" :modal="true">
                    <div class="flex align-items-center justify-content-center">
                        <i class="pi pi-exclamation-triangle mr-3" style="font-size: 2rem" />
                        <span v-if="client">Are you sure you want to delete <b>{{ client.company_name }}</b>?</span>
                    </div>
                    <template #footer>
                        <Button label="No" icon="pi pi-times" class="p-button-text" @click="deleteClientDialog = false" />
                        <Button label="Yes" icon="pi pi-check" class="p-button-text" @click="deleteClient" />
                    </template>
                </Dialog>

                <Dialog v-model:visible="deleteClientsDialog" :style="{ width: '450px' }" header="Confirm" :modal="true">
                    <div class="flex align-items-center justify-content-center">
                        <i class="pi pi-exclamation-triangle mr-3" style="font-size: 2rem" />
                        <span v-if="client">Are you sure you want to delete the selected clients?</span>
                    </div>
                    <template #footer>
                        <Button label="No" icon="pi pi-times" class="p-button-text" @click="deleteClientsDialog = false" />
                        <Button label="Yes" icon="p-button-danger" class="p-button-text" @click="deleteSelectedClients" />
                    </template>
                </Dialog>
            </div>
        </div>
    </div>
</template>

<style scoped lang="scss">
@import '@/assets/demo/styles/badges.scss';
</style>
