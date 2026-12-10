import { LightningElement, api } from 'lwc';
import getLoginActivity from '@salesforce/apex/LoginHistoryController.getLoginActivity';

const MILLISECONDS_PER_DAY = 24 * 60 * 60 * 1000;

export default class LoginHistoryTimeline extends LightningElement {
    sessions;
    errorMessage;
    responseMessage;
    _recordId;
    isLoading = false;
    isRefreshing = false;
    refreshVersion = 0;

    @api
    get recordId() {
        return this._recordId;
    }

    set recordId(value) { 
        const recordChanged =  value !== this._recordId;
        this._recordId = value;
        if ( recordChanged && value && this.isConnected ) {
            this.loadLoginHistory();
        }
    }

    connectedCallback() { 
        if (this._recordId) {
            this.loadLoginHistory();
        }
    }

    async fetchLoginHistory() {
        const responseJson = await getLoginActivity({ recordId: this.recordId  });
        console.log( 'Apex response:', responseJson );

        const data = responseJson  ? JSON.parse(responseJson) : {};

        this.sessions = Array.isArray(data.sessionsWrappers) ? data.sessionsWrappers.map(  (session) => ({ ...session }) ) : [];
        this.responseMessage = data.message || '';
        console.log( 'Updated sessions:', JSON.stringify(this.sessions)  );
    }

    async loadLoginHistory() {
        if (!this.recordId || this.isLoading) {
            return;
        }

        this.isLoading = true;
        this.errorMessage = undefined;

        try { 
            await this.fetchLoginHistory();
        } catch (error) {
            this.sessions = [];
            this.responseMessage = '';

            this.errorMessage = error?.body?.message || error?.message || 'Unable to load login history.';
        } finally {
            this.isLoading = false;
        }
    }

async handleRefresh() {
    if ( !this.recordId || this.isRefreshing ) {
        return;
    }

    this.isRefreshing = true;
    this.errorMessage = undefined;

    try {
        await this.fetchLoginHistory();
        // Recreate child-card instances.
        this.refreshVersion += 1;
    } catch (error) {
        console.error( 'Refresh error:', JSON.stringify(error) );
        this.errorMessage = error?.body?.message || error?.message || 'Unable to refresh login history.';
    } finally {
        this.isRefreshing = false;
    }
}

    get hasError() {
        return Boolean(this.errorMessage);
    }

    get hasSessions() {
        return ( Array.isArray(this.sessions) && this.sessions.length > 0 );
    }

    get hasGroups() {
        return this.groups.length > 0;
    }

    get groups() {
        const now = new Date();
        const todayStr = this.formatGroupDate(now);
        const yesterday = new Date(now);

        yesterday.setDate( yesterday.getDate() - 1  );

        const yesterdayStr = this.formatGroupDate(yesterday);
        const startOfWeek = this.getStartOfWeek(now);
        const weekStr = 'Week of ' +  startOfWeek.toLocaleDateString( 'en-US', {
                                                                                    month: 'long',
                                                                                    day: 'numeric'
                                                                                }
                                                                            );
        const lastWeekStart = new Date(startOfWeek);
        lastWeekStart.setDate(lastWeekStart.getDate() - 7);

        const lastWeekStr = 'Week of ' + lastWeekStart.toLocaleDateString('en-US', {
                                                                                        month: 'long',
                                                                                        day: 'numeric'
                                                                                    });

        const monthStr = now.toLocaleDateString( 'en-US', {
                                                            month: 'long',
                                                            year: 'numeric'
                                                            }
                                                        );

        const quarter = Math.floor( now.getMonth() / 3  ) + 1;
        const quarterStr = `Q${quarter} ${now.getFullYear()}`;
        const GROUP_ORDER = [
                                {
                                    key: 'today',
                                    label: 'Today',
                                    sub: todayStr
                                },
                                {
                                    key: 'yesterday',
                                    label: 'Yesterday',
                                    sub: yesterdayStr
                                },
                                {
                                    key: 'week',
                                    label: 'This week',
                                    sub: weekStr
                                },
                                {
                                    key: 'lastWeek',
                                    label: 'Last week',
                                    sub: lastWeekStr
                                },
                                {
                                    key: 'month',
                                    label: 'This month',
                                    sub: monthStr
                                },
                                {
                                    key: 'quarter',
                                    label: 'This quarter',
                                    sub: quarterStr
                                },
                                {
                                    key: 'earlier',
                                    label: 'Long ago',
                                    sub: ''
                                }
                            ];

        const sortedSessions =  [...(this.sessions || [])].sort(
                                                                (firstSession, secondSession) => {
                                                                    const firstDate =
                                                                        this.getSessionDate(firstSession);

                                                                    const secondDate =
                                                                        this.getSessionDate(secondSession);

                                                                    return (
                                                                        secondDate.getTime() -
                                                                        firstDate.getTime()
                                                                    );
                                                                }
                                                            );

        return GROUP_ORDER
            .map((definition) => {
                const matchingSessions =
                    sortedSessions.filter(
                        (session) =>
                            this.resolveDateGroup(
                                session
                            ) === definition.key
                    );

                return {
                    key: definition.key,
                    label: definition.label,
                    subtitle: definition.sub,
                    contentId: `history-group-content-${definition.key}`,
                    sessions: matchingSessions.map(
                                                    (session, index) => ({
                                                        key:
                                                            `${
                                                                session.id ||
                                                                session.Id ||
                                                                `${definition.key}-${index}`
                                                            }-${this.refreshVersion}` ,
                                                        session,
                                                        index,
                                                        // Only the globally most recent session is expanded
                                                        isMostRecent: session === sortedSessions[0],                                                        
                                                        dateLabel:
                                                            this.formatSessionDate(
                                                                this.getSessionDateValue(
                                                                    session
                                                                )
                                                            )
                                                    })
                                                )
                         };
                    })
                    .filter(
                        (group) =>
                            group.sessions.length > 0
                    );
    }

    getSessionDateValue(session) {
          return ( session?.activityLoginTime || null );
    }

    getSessionDate(session) {
        const dateValue = this.getSessionDateValue(session);
        if (!dateValue) {
            return new Date(0);
        }

        const parsedDate = new Date(dateValue);
        if ( Number.isNaN( parsedDate.getTime() ) ) {
            return new Date(0);
        }
        return parsedDate;
    }

    resolveDateGroup(session) {
        const eventDate = this.getSessionDate(session);
        if ( eventDate.getTime() === 0 ) {
            return 'earlier';
        }

        const now = new Date();
        const today = this.startOfDay(now);
        const eventDay = this.startOfDay(eventDate);
        const differenceInDays =  Math.floor( ( today.getTime() - eventDay.getTime() ) / MILLISECONDS_PER_DAY );

        if (differenceInDays === 0) {
            return 'today';
        }

        if (differenceInDays === 1) {
            return 'yesterday';
        }

        const startOfWeek = this.getStartOfWeek(now);
        if ( eventDay >= startOfWeek && eventDay < today ) {
            return 'week';
        }

        const startOfLastWeek = new Date(startOfWeek);
        startOfLastWeek.setDate(startOfLastWeek.getDate() - 7);
        if ( eventDay >= startOfLastWeek && eventDay < startOfWeek ) {
            return 'lastWeek';
        }
        if ( eventDate.getFullYear() === now.getFullYear() && eventDate.getMonth() === now.getMonth() ) {
            return 'month';
        }

        const eventQuarter =  Math.floor( eventDate.getMonth() / 3 );
        const currentQuarter = Math.floor( now.getMonth() / 3 );
        if ( eventDate.getFullYear() === now.getFullYear() && eventQuarter === currentQuarter ) {
            return 'quarter';
        }
        return 'earlier';
    }

    getStartOfWeek(date) {
        const result = this.startOfDay(date);
        const day = result.getDay();
        const offset = day === 0 ? -6 : 1 - day;

        result.setDate( result.getDate() + offset );

        return result;
    }

    startOfDay(date) {
        return new Date( date.getFullYear(), date.getMonth(), date.getDate() );
    }

    formatGroupDate(date) {
        return date.toLocaleDateString( 'en-US', {
                                                    weekday: 'long',
                                                    month: 'long',
                                                    day: 'numeric'
                                                  }
                                     );
    }

    formatSessionDate(value) {
        if (!value) {
            return '';
        }

        const date = new Date(value);

        if (Number.isNaN(date.getTime())) {
            return '';
        }

        return date.toLocaleString('en-GB', {
            day: '2-digit',
            month: 'short',
            year: 'numeric',
            hour: '2-digit',
            minute: '2-digit',
            hour12: false
        });
    }
}