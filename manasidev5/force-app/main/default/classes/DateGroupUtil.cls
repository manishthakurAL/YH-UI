public class DateGroupUtil {

    public static final String GROUP_UPCOMING  = 'upcoming';
    public static final String GROUP_TODAY     = 'today';
    public static final String GROUP_YESTERDAY = 'yesterday';
    public static final String GROUP_WEEK      = 'week';
    public static final String GROUP_MONTH     = 'month';
    public static final String GROUP_QUARTER   = 'quarter';
    public static final String GROUP_EARLIER   = 'earlier';

    public static final String BUSINESS_TIME_ZONE = 'Asia/Riyadh';

    public static String determineDateGroup(Datetime eventDatetime) {
        return determineDateGroup(eventDatetime, Datetime.now(), BUSINESS_TIME_ZONE);
    }

    
    public static String determineDateGroup(Datetime eventDatetime,
                                            Datetime referenceDatetime,
                                            String timeZoneId) {
        if (eventDatetime == null) {
            return GROUP_EARLIER;
        }

        Date today     = toLocalDate(referenceDatetime, timeZoneId);
        Date eventDate = toLocalDate(eventDatetime, timeZoneId);

        if (eventDate > today) {
            return GROUP_UPCOMING;
        }

        Date yesterday = today.addDays(-1);
        if (eventDate == today)     { return GROUP_TODAY; }
        if (eventDate == yesterday) { return GROUP_YESTERDAY; }
        
        Integer daysSinceMonday = Math.mod(
            Date.newInstance(1900, 1, 1).daysBetween(today), 7
        ); // 0 = Mon ... 6 = Sun
        Date startOfThisWeek = today.addDays(-daysSinceMonday);
        if (eventDate >= startOfThisWeek) { return GROUP_WEEK; }

        if (eventDate >= today.toStartOfMonth()) { return GROUP_MONTH; }

        Integer startMonthOfQuarter = ((today.month() - 1) / 3) * 3 + 1;
        Date startOfThisQuarter = Date.newInstance(today.year(), startMonthOfQuarter, 1);
        if (eventDate >= startOfThisQuarter) { return GROUP_QUARTER; }

        return GROUP_EARLIER;
    }

    private static Date toLocalDate(Datetime dt, String timeZoneId) {
        List<String> ymd = dt.format('yyyy-MM-dd', timeZoneId).split('-');
        return Date.newInstance(
            Integer.valueOf(ymd[0]),
            Integer.valueOf(ymd[1]),
            Integer.valueOf(ymd[2])
        );
    }
}