import axios from 'axios';

const baseURL = 'http://localhost:8000/api'; // Replace with your Laravel API URL

const apiClient = axios.create({
  baseURL,
  headers: {
    // You can add headers here if needed (e.g., authentication headers)
    // Example:
    // 'Authorization': 'Bearer YOUR_ACCESS_TOKEN',
  },
});

export default function useApiClient() {
  return apiClient;
}