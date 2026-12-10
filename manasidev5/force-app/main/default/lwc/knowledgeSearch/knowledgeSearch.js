import { LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import * as labels from 'c/labelService';

const GLOBAL_SEARCH_PATH = 'global-search';

export default class KnowledgeSearch extends NavigationMixin(LightningElement) {
    label = {
        searchPlaceholder: labels.CP_HelpSearchPlaceholder,
        searchButton: labels.CP_HelpSearchButton
    };

    searchTerm = '';

    connectedCallback() {
        this.searchTerm = this.getSearchTermFromUrl();
    }

    handleSearchTermChange(event) {
        this.searchTerm = event.target.value;
    }

    handleSearchSubmit(event) {
        event.preventDefault();

        const term = this.searchTerm.trim();

        if (!term) {
            this.focusSearchInput();
            return;
        }

        const basePath = this.siteBasePath;
        const searchUrl =
            `${basePath}${GLOBAL_SEARCH_PATH}/${encodeURIComponent(term)}`;

        if (this.isHomePage(basePath)) {
            window.open(searchUrl, '_blank', 'noopener,noreferrer');
            return;
        }

        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: searchUrl
            }
        });
    }

    getSearchTermFromUrl() {
        const match = window.location.pathname.match(
            new RegExp(`/${GLOBAL_SEARCH_PATH}/([^/]+)`)
        );

        if (!match?.[1]) {
            return '';
        }

        try {
            return decodeURIComponent(match[1]);
        } catch {
            return match[1];
        }
    }

    get siteBasePath() {
        return window.location.pathname.match(/^\/[^/]+\/s\//)?.[0] ?? '/';
    }

    get searchButtonAriaLabel() {
        return this.isHomePage(this.siteBasePath)
            ? `${this.label.searchButton}, opens in a new tab`
            : this.label.searchButton;
    }

    isHomePage(basePath) {
        const currentPath = window.location.pathname;

        return (
            currentPath === basePath ||
            currentPath === basePath.replace(/\/$/, '')
        );
    }

    focusSearchInput() {
        this.template.querySelector('.search-input')?.focus();
    }
}