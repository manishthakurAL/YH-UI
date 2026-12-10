import { LightningElement } from 'lwc';
import getSorWorkTypes from '@salesforce/apex/SORSearchController.getSorWorkTypes';

const COLUMNS = [ { label: 'SOR Code', fieldName: 'sorCode', type: 'text', sortable: true, hideDefaultActions: true  },
                  { label: 'Description', fieldName: 'description', type: 'text', sortable: true, hideDefaultActions: true },
                  { label: 'UOM', fieldName: 'uom', type: 'text', sortable: true, hideDefaultActions: true },
                  { label: 'Unit Price', fieldName: 'unitPrice', type: 'currency', sortable: true, hideDefaultActions: true },
                  { label: 'Job Priority', fieldName: 'jobPriority', type: 'text', hideDefaultActions: true },
                  { label: 'Main Trade', fieldName: 'mainTrade', type: 'text', hideDefaultActions: true }
                ];

export default class WorkTypeTable extends LightningElement {

    columns = COLUMNS;
    rows = [];

    cursorValue = null;
    cursorRecordId = null;

    sortBy = 'sorCode';
    sortDirection = 'asc';

    searchInput = '';
    searchTerm = '';

    hasMore = true;
    isLoading = false;
    initialLoadComplete = false;

    selectedRecords = new Map();

    connectedCallback() {
        this.loadInitialData();
    }

    handleSearchInput(event) {
        this.searchInput = event.target.value;
    }

    handleSearchKeydown(event) {
        if (event.key === 'Enter') {
            this.handleSearch();
        }
    }

    async handleSearch() {
        if (this.isLoading) {
            return;
        }

        this.searchTerm = this.searchInput?.trim() ?? '';
        this.resetPagination();
        await this.loadWorkTypes();
    }

    async loadInitialData() {
        if (this.initialLoadComplete) {
            return;
        }
        await this.loadWorkTypes();
    }

    async loadWorkTypes() {
        if (this.isLoading || !this.hasMore) {
            return;
        }
        this.isLoading = true;

        try {
            const result = await getSorWorkTypes({
                                    cursorSorCode: this.cursorValue,
                                    cursorRecordId: this.cursorRecordId,
                                    sortField: this.sortBy,
                                    sortDirection: this.sortDirection,
                                    searchTerm: this.searchTerm                 
                                });

            const newRecords = (result?.rows ?? []).map(row => ({
                                    workTypeId: row.wtRec?.Id,
                                    sorCode: row.wtRec?.Name,
                                    description: row.wtRec?.Description__c,
                                    uom: row.pbeRec?.UOM__c,
                                    unitPrice: row.pbeRec?.UnitPrice, 
                                    jobPriority: 'Unknown',
                                    mainTrade: 'Unknown'
                                }));

            this.rows = [ ...this.rows, ...newRecords ];
            this.cursorValue = result?.cursorValue ?? null;
            this.cursorRecordId = result?.cursorRecordId ?? null;
            this.hasMore = result?.hasMore ?? false;

        } catch (error) {
            console.error( 'Error loading WorkTypes:', error );
            this.hasMore = false;
        } finally {
            this.isLoading = false;
            this.initialLoadComplete = true;
        }
    }

    async handleSort(event) {
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.rows = [];
        this.cursorValue = null;
        this.cursorRecordId = null;
        this.hasMore = true;

        await this.loadWorkTypes();
    }

    async handleLoadMore(event) {
        const datatable = event.target;

        if (!this.hasMore) {
            datatable.enableInfiniteLoading = false;
            return;
        }

        if (this.isLoading) {
            return;
        }
        datatable.isLoading = true;

        try {
            await this.loadWorkTypes();
            if (!this.hasMore) {
                datatable.enableInfiniteLoading = false;
            }
        } finally {
            datatable.isLoading = false;
        }
    }

    get disableAdd() {
        return ( this.selectedRecords.size === 0 ||  this.isLoading );
    }

    get addButtonVariant() {
        return this.disableAdd ? 'neutral' : 'brand';
    }

    handleRowSelection(event) {
        const selectedRows = event.detail.selectedRows ?? [];
        const updatedSelections = new Map();

        selectedRows.forEach(row => {
                                updatedSelections.set(
                                    row.workTypeId,
                                    row
                                );
                            });

        this.selectedRecords = updatedSelections;
    }

    handleAdd(){
        if (this.disableAdd) {
            return;
        }
        
        const recordsToAdd = [ ...this.selectedRecords.values() ].map(row => ({
                                    sorCode: row.sorCode,
                                    sorDescription: row.description,
                                    location: '',
                                    note: ''
                                }));

        if (!recordsToAdd.length) {
            return;
        }

        this.dispatchEvent( new CustomEvent('sorsadded', {
                                    detail: recordsToAdd,
                                    bubbles: true,
                                    composed: true
                                })
                            );
        this.selectedRecords = new Map();
        const datatable = this.template.querySelector( 'lightning-datatable' );
        if (datatable) {
            datatable.selectedRows = [];
        }
    }

    resetPagination() {
        this.rows = [];
        this.cursorValue = null;
        this.cursorRecordId = null;
        this.hasMore = true;
    }

    get hasRows() {
        return this.rows.length > 0;
    }

    get showNoResults() {
        return (  this.initialLoadComplete && !this.isLoading && this.rows.length === 0  );
    }
}