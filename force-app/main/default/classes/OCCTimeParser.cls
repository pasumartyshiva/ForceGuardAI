public with sharing class OCCTimeParser {
    @InvocableMethod(Label = 'Parse OCC Time')
    public static List<Datetime> parseOccDatetimeString(List<String> datetimeStrings) {
        List<Datetime> results = new List<Datetime>();
        for (String dtStr : datetimeStrings) {
            results.add(parseDtString(dtStr));
        }
        return results;
    }

    public static Datetime parseDtString(String dtStr) {
        if (dtStr == null) return null;

        List<String> splitDatetime = dtStr.split(' ');
        List<String> dateParts = splitDatetime[0].split('/');
        List<String> timeParts = splitDatetime[1].split(':');
        String amPmStr = splitDatetime[2];

        return Datetime.newInstanceGmt(
            Integer.valueOf(dateParts[2]),
            Integer.valueOf(dateParts[0]),
            Integer.valueOf(dateParts[1]),
            Integer.valueOf(timeParts[0] + (amPmStr == 'PM' ? 12 : 0)),
            Integer.valueOf(timeParts[1]),
            Integer.valueOf(timeParts[2])
        );
    }
}