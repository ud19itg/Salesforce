import { LightningElement, api } from 'lwc';
import ChartJS from '@salesforce/resourceUrl/chartjs';
import { loadScript } from 'lightning/platformResourceLoader';

export default class StorageChart extends LightningElement {
  @api chartType;
  @api title;
  chartInitialized = false;

  renderedCallback() {
    if (this.chartInitialized) return;
    this.chartInitialized = true;

    loadScript(this, ChartJS).then(() => {
      const ctx = this.template.querySelector('canvas').getContext('2d');
      new window.Chart(ctx, {
        type: this.chartType,
        data: {
          labels: ['Object A', 'Object B', 'Object C'],
          datasets: [{
            label: 'Storage (MB)',
            data: [120, 90, 60],
            backgroundColor: ['#0070d2', '#00a1e0', '#00c6ff']
          }]
        },
        options: {
          responsive: true,
          maintainAspectRatio: false
        }
      });
    });
  }
}
