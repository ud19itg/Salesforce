import { LightningElement, wire, track } from 'lwc';
import getLicenseSummary from '@salesforce/apex/LicenseSummaryController.getLicenseSummary';
import chartjs from '@salesforce/resourceUrl/chartjs';
import { loadScript } from 'lightning/platformResourceLoader';

export default class UnifiedAuditView extends LightningElement {
    @track licenseData = [];
    @track filteredLicenseData = [];
    @track licenseOptions = [];
    selectedLicenseType = 'All';

    totalLicenses = 0;
    usedLicenses = 0;
    remainingLicenses = 0;
    inactiveLicenses = 0;            // 🔹 New
    topLicenseTypeByUsage = 'N/A';   // 🔹 New

    chartJsInitialized = false;
    charts = {};

    // 🔹 Fixed color mapping (no random colors)
    licenseColors = {
        'Sales Cloud': '#36A2EB',
        'Service Cloud': '#FF6384',
        'Chatter Free': '#0d78cfff',
        'Marketing Cloud': '#FFCE56',
        'Community': '#9966FF',
        'Salesforce': '#8b92ebff',
        'Analytics Cloud': '#8ec9faff',   
        'Unknown': '#85c7f3ff'
    };

    // 🔹 Name mapping (replace backend names with UI-friendly ones)
    licenseNameMap = {
        'Analytics Cloud Integration': 'Analytics Cloud',
        'Platform': 'Salesforce Platform',
        'Content': 'Salesforce Content'
    };

    @wire(getLicenseSummary)
    wiredLicenseSummary({ error, data }) {
        if (data) {
            // ✅ Map license names before storing
            this.licenseData = data.map(lic => ({
                ...lic,
                licenseName: this.licenseNameMap[lic.licenseName] || lic.licenseName || 'Unknown'
            }));

            // Build dropdown options
            this.licenseOptions = [
                { label: 'All', value: 'All' },
                ...this.licenseData.map(lic => ({
                    label: lic.licenseName,
                    value: lic.licenseName
                }))
            ];

            // Default = show all licenses
            this.filteredLicenseData = this.licenseData;

            this.totalLicenses = this.licenseData.reduce((sum, lic) => sum + lic.totalLicenses, 0);
            this.usedLicenses = this.licenseData.reduce((sum, lic) => sum + lic.usedLicenses, 0);
            this.remainingLicenses = this.totalLicenses - this.usedLicenses;

            // 🔹 Inactive Licenses Count
            this.inactiveLicenses = this.licenseData
                .filter(lic => lic.status && lic.status.toLowerCase() === 'Disabled')
                .reduce((sum, lic) => sum + (lic.totalLicenses || 0), 0);

            // 🔹 Top License Type by Usage
            const topUsed = this.licenseData.reduce((max, lic) =>
                lic.usedLicenses > (max?.usedLicenses || 0) ? lic : max, null
            );
            this.topLicenseTypeByUsage = topUsed ? topUsed.licenseName : 'N/A';

            if (this.chartJsInitialized) {
                this.renderCharts();
            }
        } else if (error) {
            console.error('Error fetching license summary', error);
        }
    }

    renderedCallback() {
        if (this.chartJsInitialized) return;
        this.chartJsInitialized = true;

        loadScript(this, chartjs)
            .then(() => {
                if (this.licenseData.length > 0) {
                    this.renderCharts();
                }
            })
            .catch(error => console.error('Chart.js loading error', error));
    }

    // 🔹 Handle dropdown change
    handleLicenseChange(event) {
        this.selectedLicenseType = event.detail.value;

        if (this.selectedLicenseType === 'All') {
            this.filteredLicenseData = this.licenseData;
        } else {
            this.filteredLicenseData = this.licenseData.filter(
                lic => lic.licenseName === this.selectedLicenseType
            );
        }
    }

    renderCharts() {
        // Total vs Unused
        this.renderDoughnutChart(
            'total',
            ['Total', 'Unused'],
            [this.totalLicenses, this.remainingLicenses],
            ['#36A2EB', '#b5e0e7ff'],
            false
        );

        // Used Licenses per type
        const usedLabels = this.licenseData
            .filter(lic => lic.usedLicenses > 0)
            .map((lic, index) => lic.licenseName || `License ${index + 1}`);

        const usedValues = this.licenseData
            .filter(lic => lic.usedLicenses > 0)
            .map(lic => lic.usedLicenses);

        const usedColors = usedLabels.map(
            label => this.licenseColors[label] || this.licenseColors['Unknown']
        );

        this.renderDoughnutChart('used', usedLabels, usedValues, usedColors, true);

        // Remaining vs Used
        let remainingColors;
        if (this.usedLicenses >= (this.totalLicenses / 2)) {
            remainingColors = ['#FF6384', '#b39999ff'];
        } else {
            remainingColors = ['#4BC0C0', '#b39999ff'];
        }

        this.renderDoughnutChart(
            'remaining',
            ['Remaining', 'Used'],
            [this.remainingLicenses, this.usedLicenses],
            remainingColors,
            false
        );
    }

    renderDoughnutChart(type, labels, values, colors, showLegend) {
        const canvas = this.template.querySelector(`canvas[data-type="${type}"]`);
        if (canvas) {
            if (this.charts[type]) this.charts[type].destroy();

            this.charts[type] = new window.Chart(canvas, {
                type: 'doughnut',
                data: {
                    labels: labels,
                    datasets: [{
                        data: values,
                        backgroundColor: colors
                    }]
                },
                options: {
                    responsive: true,
                    cutout: '70%',
                    plugins: {
                        legend: { display: showLegend, position: 'bottom' }
                    }
                }
            });
        }
    }

    // 🔹 CSV Export
    exportCSV() {
        if (!this.filteredLicenseData || this.filteredLicenseData.length === 0) {
            alert('No data available to export');
            return;
        }

        // Prepare CSV Header
        let csv = 'License Name,Total Licenses,Used Licenses,Remaining Licenses,Status\n';

        // Add data rows
        this.filteredLicenseData.forEach(lic => {
            csv += `${lic.licenseName || 'Unknown'},${lic.totalLicenses},${lic.usedLicenses},${lic.remainingLicenses},${lic.status}\n`;
        });

        // Add summary row for inactive & top license
        csv += `\nInactive Licenses,${this.inactiveLicenses}\n`;
        csv += `Top License By Usage,${this.topLicenseTypeByUsage}\n`;
        

        // Create hidden link element for download
        const element = document.createElement('a');
        element.href = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csv);
        element.target = '_blank';
        element.download = 'LicenseSummary.csv';
        document.body.appendChild(element);
        element.click();
        document.body.removeChild(element);
    }
}
