import { LightningElement, wire, track } from 'lwc';
import getStorageOverview from '@salesforce/apex/StorageController.getStorageOverview';
import { loadScript } from 'lightning/platformResourceLoader';
import chartjs from '@salesforce/resourceUrl/chartjs';

export default class UnifiedStorageView extends LightningElement {
    @track storage;   // will hold Apex result
    chartInitialized = false;

    // File datatable columns
    fileColumns = [
        { label: 'File Name', fieldName: 'title', type: 'text' },
        { label: 'Size (MB)', fieldName: 'sizeMB', type: 'number' },
        { label: 'Type', fieldName: 'fileType', type: 'text' }
    ];

    // Wire Apex
    @wire(getStorageEstimates)
    wiredStorage({ error, data }) {
        if (data) {
            this.storage = data;
            this.initCharts();
        } else if (error) {
            console.error('Error fetching storage estimates:', error);
        }
    }

    // Getters for HTML binding (Data Storage)
    get formattedDataTotalMB() { return this.formatNumber(this.storage?.dataTotalMB); }
    get formattedDataUsedMB() { return this.formatNumber(this.storage?.dataUsedMB); }
    get formattedDataRemainingMB() { return this.formatNumber(this.storage?.dataRemainingMB); }

    // Getters for HTML binding (File Storage)
    get formattedFileTotalMB() { return this.formatNumber(this.storage?.fileTotalMB); }
    get formattedFileUsedMB() { return this.formatNumber(this.storage?.fileUsedMB); }
    get formattedFileRemainingMB() { return this.formatNumber(this.storage?.fileRemainingMB); }

    // Utility for formatting
    formatNumber(num) {
        if (num === null || num === undefined) return '';
        return new Intl.NumberFormat().format(num);
    }

    // Initialize Charts after ChartJS loads
    renderedCallback() {
        if (this.chartInitialized) return;
        this.chartInitialized = true;

        Promise.all([ loadScript(this, chartjs) ])
            .then(() => {
                this.initCharts();
            })
            .catch(error => {
                console.error('Error loading ChartJS', error);
            });
    }

    initCharts() {
        if (!this.storage || !window.Chart) return;

        // Data Chart
        const dataCtx = this.template.querySelector('canvas[data-id="dataChart"]');
        if (dataCtx) {
            new Chart(dataCtx, {
                type: 'doughnut',
                data: {
                    labels: ['Used', 'Remaining'],
                    datasets: [{
                        data: [this.storage.dataUsedMB, this.storage.dataRemainingMB],
                        backgroundColor: ['#0070d2', '#e0e0e0']
                    }]
                },
                options: {
                    responsive: true,
                    plugins: { legend: { position: 'bottom' } }
                }
            });
        }

        // File Chart
        const fileCtx = this.template.querySelector('canvas[data-id="fileTypeChart"]');
        if (fileCtx && this.storage.fileTypes) {
            new Chart(fileCtx, {
                type: 'bar',
                data: {
                    labels: this.storage.fileTypes.map(f => f.type),
                    datasets: [{
                        label: 'Size (MB)',
                        data: this.storage.fileTypes.map(f => f.sizeMB),
                        backgroundColor: '#0070d2'
                    }]
                },
                options: {
                    responsive: true,
                    plugins: { legend: { display: false } }
                }
            });
        }
    }
}
