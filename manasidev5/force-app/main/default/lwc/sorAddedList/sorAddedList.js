import { LightningElement, api } from 'lwc';
import getSorDescriptions from '@salesforce/apex/SORAddedListController.getSorDescriptions';

const COLUMNS = [ {
                      label: 'SOR Code',
                      fieldName: 'sorCode',
                      type: 'text',
                      sortable: true,
                      hideDefaultActions: true
                  },
                  {
                      label: 'SOR Description',
                      fieldName: 'sorDescription',
                      type: 'text',
                      sortable: true,
                      wrapText: true,
                      hideDefaultActions: true
                  },
                  {
                      type: 'action',
                      typeAttributes: {
                          rowActions: [
                              { label: 'Remove', name: 'remove' }
                          ]
                      }
                  }
                ];

export default class SorAddedList extends LightningElement {
    @api sorList = [];

    columns = COLUMNS;
    sortedBy;
    sortedDirection = 'asc';
    selectedRowIds = [];

    @api
    addSor(sor) {
        if (!sor || !sor.sorCode) {
            return;
        }
        const id = `${sor.sorCode}-${this.sorList.length}-${Date.now()}`;
        this.sorList = [...this.sorList, { ...sor, id }];

        getSorDescriptions({ sorCodes: [sor.sorCode] })
            .then((descriptions) => {
                const description = descriptions[sor.sorCode];
                if (!description) {
                    return;
                }
                this.sorList = this.sorList.map((existing) =>
                    existing.id === id ? { ...existing, sorDescription: description } : existing
                );
            })
            .catch((error) => {
                console.error('Error fetching WorkType description for', sor.sorCode, error);
            });
    }

    get hasSors() {
        return this.sorList && this.sorList.length > 0;
    }

    get hasSelectedRows() {
        return this.selectedRowIds.length > 0;
    }

    handleRowSelection(event) {
        this.selectedRowIds = event.detail.selectedRows.map((row) => row.id);
    }

    handleRowAction(event) {
        if (event.detail.action.name === 'remove') {
            this.removeRows([event.detail.row.id]);
        }
    }

    handleRemoveSelected() {
        this.removeRows(this.selectedRowIds);
    }

    removeRows(idsToRemove) {
        const idSet = new Set(idsToRemove);
        this.selectedRowIds = this.selectedRowIds.filter((id) => !idSet.has(id));
        this.sorList = this.sorList.filter((sor) => !idSet.has(sor.id));
    }

    handleSort(event) {
        const { fieldName, sortDirection } = event.detail;
        const reverse = sortDirection === 'asc' ? 1 : -1;

        this.sorList = [...this.sorList].sort((a, b) => {
            const valueA = a[fieldName] ?? '';
            const valueB = b[fieldName] ?? '';
            return reverse * String(valueA).localeCompare(String(valueB));
        });
        this.sortedBy = fieldName;
        this.sortedDirection = sortDirection;
    }
}