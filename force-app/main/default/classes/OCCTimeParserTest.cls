@IsTest
private class OCCTimeParserTest {
    @IsTest
    static void testDateParse() {
        String dtStr = '7/31/2024 12:49:22 PM';
        Datetime dt = OCCTimeParser.parseOccDatetimeString(new String[]{dtStr}).get(0);
        Assert.areEqual(1726750162000L, dt.getTime());
    }
}