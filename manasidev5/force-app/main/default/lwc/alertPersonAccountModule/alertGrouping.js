/**
 * Pure grouping logic for the Person Account Alerts component.
 *
 * Alerts are grouped into UI groups (AlertConfig__mdt.GroupName__c) and, within a group,
 * into one row per Alert Sub Category label. Alerts of different Types (Person, Property,
 * Tenancy) that share a Sub Category label are merged into the same row so the notes view
 * lists all of them together. Each alert record stays a separate note card.
 */

const UNORDERED = 9999;

export const DEFAULT_CONFIG = Object.freeze({
    GroupName__c: 'General Information',
    Type__c: 'Property',
    Category__c: 'General Alert',
    SubCategory__c: 'General Alert',
    SubCategoryDisplayText__c: 'General Alert',
    GroupIcon__c: 'General_alert',
    SubGroupIcon__c: 'General_alert',
    GroupOrder__c: UNORDERED,
    SubGroupOrder__c: UNORDERED,
    ShowNotesToFSDispatchers__c: true,
    ShowNotesToFSResource__c: true,
    IsVisibleToFSDispatchers__c: true,
    IsVisibleToFSResource__c: true
});

export function clean(value) {
    return (value || '').trim();
}

export function normalise(value) {
    return clean(value).toLowerCase();
}

export function configKey(type, category, subCategory) {
    return `${normalise(type)}_${normalise(category)}_${normalise(subCategory)}`;
}

function orderOf(value) {
    return value === null || value === undefined ? UNORDERED : value;
}

function byNewestStart(a, b) {
    const aTime = a.startDateRaw ? new Date(a.startDateRaw).getTime() : -Infinity;
    const bTime = b.startDateRaw ? new Date(b.startDateRaw).getTime() : -Infinity;
    return bTime - aTime;
}

/**
 * @param {Array} alerts   flattened alert records: { id, type, category, subcategory, startDateRaw, ... }
 * @param {Array} configs  AlertConfig__mdt records for the Person Account View
 * @param {Object} rules   { canView(config), canViewNotes(config), iconFor(iconName) }
 * @returns {Array} groups sorted by GroupOrder__c, each with sorted subCategories and sorted notes
 */
export function groupAlerts(alerts, configs, rules) {
    const configIndex = new Map();
    (configs || []).forEach((config) => {
        configIndex.set(configKey(config.Type__c, config.Category__c, config.SubCategory__c), config);
    });

    const groups = new Map();
    (alerts || []).forEach((alert) => {
        const config = configIndex.get(configKey(alert.type, alert.category, alert.subcategory)) || DEFAULT_CONFIG;
        if (rules.canView(config)) {
            const groupName = clean(config.GroupName__c);
            if (!groups.has(groupName)) {
                groups.set(groupName, {
                    key: groupName,
                    displayName: groupName,
                    groupOrder: orderOf(config.GroupOrder__c),
                    rows: new Map()
                });
            }
            const group = groups.get(groupName);
            group.groupOrder = Math.min(group.groupOrder, orderOf(config.GroupOrder__c));

            const label = clean(config.SubCategoryDisplayText__c) || clean(config.SubCategory__c);
            const rowKey = `${groupName}::${normalise(label)}`;
            if (!group.rows.has(rowKey)) {
                group.rows.set(rowKey, {
                    key: rowKey,
                    displayName: label,
                    groupName: groupName,
                    iconName: config.SubGroupIcon__c,
                    iconUrl: rules.iconFor(config.SubGroupIcon__c),
                    order: orderOf(config.SubGroupOrder__c),
                    isNoteVisible: false,
                    notes: []
                });
            }
            const row = group.rows.get(rowKey);
            row.order = Math.min(row.order, orderOf(config.SubGroupOrder__c));
            row.isNoteVisible = row.isNoteVisible || rules.canViewNotes(config);
            row.notes.push({ ...alert, heading: label, iconUrl: row.iconUrl });
        }
    });

    return Array.from(groups.values())
        .map((group) => {
            const subCategories = Array.from(group.rows.values())
                .map((row) => ({
                    ...row,
                    count: row.notes.length,
                    label: `${row.displayName} (${row.notes.length})`,
                    notes: [...row.notes].sort(byNewestStart)
                }))
                .sort((a, b) => a.order - b.order || a.displayName.localeCompare(b.displayName));
            return {
                key: group.key,
                displayName: group.displayName,
                groupOrder: group.groupOrder,
                subCategories: subCategories,
                count: subCategories.length,
                label: `${group.displayName} (${subCategories.length})`
            };
        })
        .sort((a, b) => a.groupOrder - b.groupOrder || a.displayName.localeCompare(b.displayName));
}